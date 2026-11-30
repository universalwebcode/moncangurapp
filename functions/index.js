const querystring = require('querystring');
const { onCall, onRequest, HttpsError } = require('firebase-functions/v2/https');
const { onDocumentCreated } = require('firebase-functions/v2/firestore');
const functionsV1 = require('firebase-functions/v1');
const { initializeApp } = require('firebase-admin/app');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');
const { getMessaging } = require('firebase-admin/messaging');
const { buildPayment, verifyNotification, paymentAuthorised, bizumMobile } = require('./redsys');

initializeApp();

const region = 'europe-southwest1';

function secret() {
  const value = process.env.REDSYS_SECRET || '';
  if (!value) throw new HttpsError('failed-precondition', 'missing-secret');
  return value;
}

function notifyUrl() {
  const project = process.env.GCLOUD_PROJECT || 'moncangur';
  return `https://${region}-${project}.cloudfunctions.net/redsysNotify`;
}

function allowedOrigin(origin) {
  let url;
  try {
    url = new URL(origin);
  } catch (error) {
    return false;
  }
  const host = url.hostname;
  if (host === 'localhost' || host === '127.0.0.1') return url.protocol === 'http:' || url.protocol === 'https:';
  if (host === 'moncangur.web.app' || host === 'moncangur.firebaseapp.com') return url.protocol === 'https:';
  return false;
}

function languageCode(lang) {
  switch (lang) {
    case 'es':
      return '001';
    case 'en':
      return '002';
    case 'fr':
      return '004';
    default:
      return '003';
  }
}

function newOrder() {
  // Redsys treats the first 4 digits as a sequence. If they stay the same, a new
  // attempt on the same booking returns SIS0051 (número de pedido repetido).
  const prefix = String(Date.now() % 10000).padStart(4, '0');
  const rest = String(Math.floor(Math.random() * 100000000)).padStart(8, '0');
  return `${prefix}${rest}`;
}

function amountCents(total) {
  const cents = Math.round(Number(total) * 100);
  if (!Number.isFinite(cents) || cents < 1 || cents > 999999999999) return 0;
  return cents;
}

async function createPayment(request) {
  if (!request.auth) throw new HttpsError('unauthenticated', 'sign-in');
  const bookingId = request.data?.bookingId || request.data?.idReserva;
  const method = request.data?.method;
  const origin = request.data?.origin;
  if (typeof bookingId !== 'string' || !bookingId) throw new HttpsError('invalid-argument', 'booking');
  if (method !== 'bizum' && method !== 'card') throw new HttpsError('invalid-argument', 'method');
  if (typeof origin !== 'string' || !allowedOrigin(origin)) throw new HttpsError('invalid-argument', 'origin');

  const ref = getFirestore().collection('reservas').doc(bookingId);
  const snap = await ref.get();
  if (!snap.exists) throw new HttpsError('not-found', 'booking');
  const data = snap.data() || {};
  if (data.padreId !== request.auth.uid) throw new HttpsError('permission-denied', 'owner');
  if (data.estadoPago === 'pagada') throw new HttpsError('failed-precondition', 'already-paid');
  if (data.tipoServicio === 'emergencia' && (data.estado !== 'confirmada' || !data.canguroId)) {
    throw new HttpsError('failed-precondition', 'waiting-carer');
  }
  const cents = amountCents(data.total);
  if (!cents) throw new HttpsError('failed-precondition', 'amount');

  const order = newOrder();
  const key = secret();
  const phone = method === 'bizum' ? bizumMobile(request.data?.phone) : '';
  const form = buildPayment({
    secret: key,
    order,
    amountCents: cents,
    fuc: process.env.REDSYS_FUC || '992244954',
    terminal: process.env.REDSYS_TERMINAL || '001',
    notifyUrl: notifyUrl(),
    urlOk: `${origin}/pago-ok.html?order=${order}`,
    urlKo: `${origin}/pago-ko.html?order=${order}`,
    method,
    phone,
    language: languageCode(request.data?.lang),
    bookingId,
    description: 'Reserva Mon Cangur',
  });

  await ref.set({
    redsysOrder: order,
    redsysAmount: String(cents),
    redsysMethod: method,
    estadoPago: 'pendiente',
    updated_time: FieldValue.serverTimestamp(),
  }, { merge: true });

  return {
    url: form.url,
    version: form.version,
    parameters: form.parameters,
    signature: form.signature,
    order,
  };
}

exports.createRedsysPayment = onCall({ region }, createPayment);
// The live function is 1st gen. Firebase refuses an in-place upgrade to 2nd gen.
exports.crearPago = functionsV1.region('us-central1').https.onCall(async (data, context) => {
  try {
    return await createPayment({ data, auth: context.auth });
  } catch (error) {
    if (error instanceof HttpsError) throw new functionsV1.https.HttpsError(error.code, error.message);
    throw error;
  }
});

function noticeFields(req) {
  const body = req.body && typeof req.body === 'object' && !Buffer.isBuffer(req.body) ? req.body : {};
  let parameters = body.Ds_MerchantParameters;
  let signature = body.Ds_Signature;
  if (!parameters || !signature) {
    const raw = req.rawBody ? req.rawBody.toString('utf8') : '';
    const parsed = querystring.parse(raw);
    parameters = parameters || parsed.Ds_MerchantParameters;
    signature = signature || parsed.Ds_Signature;
  }
  return { parameters, signature };
}

async function pushTokens(ids) {
  const db = getFirestore();
  const tokens = [];
  for (const id of ids) {
    if (typeof id !== 'string' || !id || id === 'moncangur') continue;
    const user = await db.collection('users').doc(id).get();
    const profile = user.data() || {};
    if (typeof profile.fcmToken === 'string' && profile.fcmToken) tokens.push(profile.fcmToken);
    if (Array.isArray(profile.fcmTokens)) {
      for (const token of profile.fcmTokens) {
        if (typeof token === 'string' && token) tokens.push(token);
      }
    }
  }
  return [...new Set(tokens)];
}

exports.notifyInbox = onDocumentCreated({ document: 'notificaciones/{noticeId}', region }, async (event) => {
  const data = event.data?.data();
  if (!data || data.cerrada === true) return;
  const userId = typeof data.userId === 'string' ? data.userId : '';
  const unique = await pushTokens([userId]);
  if (!unique.length) return;
  const title = typeof data.titulo === 'string' && data.titulo.trim() ? data.titulo.trim() : 'Mon Cangur';
  const body = typeof data.cuerpo === 'string' && data.cuerpo.trim() ? data.cuerpo.trim() : title;
  await getMessaging().sendEachForMulticast({
    tokens: unique,
    notification: { title, body },
    android: {
      priority: 'high',
      notification: { channelId: 'moncangur_avisos', sound: 'default' },
    },
    data: {
      noticeId: event.params.noticeId,
      tipo: typeof data.tipo === 'string' ? data.tipo : '',
      reservaId: typeof data.reservaId === 'string' ? data.reservaId : '',
    },
  });
});

exports.redsysNotify = onRequest({ region, invoker: 'public' }, async (req, res) => {
  if (req.method !== 'POST') {
    res.status(405).send('POST');
    return;
  }
  const { parameters, signature } = noticeFields(req);
  const key = (process.env.REDSYS_SECRET || '').trim();
  if (!parameters || !signature || !key) {
    console.info('redsys-notify bad-request');
    res.status(400).send('bad-request');
    return;
  }
  let checked;
  try {
    checked = verifyNotification(parameters, signature, key);
  } catch (error) {
    console.info(error && error.message === 'bad-key' ? 'redsys-notify bad-key' : 'redsys-notify bad-signature');
    res.status(400).send('bad-signature');
    return;
  }
  if (!checked.ok) {
    console.info('redsys-notify mismatch');
    res.status(400).send('bad-signature');
    return;
  }
  const params = checked.params;
  const order = String(params.Ds_Order || '');
  const bookingId = String(params.Ds_MerchantData || '');
  const db = getFirestore();
  let ref = bookingId ? db.collection('reservas').doc(bookingId) : null;
  if (ref) {
    const snap = await ref.get();
    if (!snap.exists || snap.data()?.redsysOrder !== order) ref = null;
  }
  if (!ref) {
    const found = await db.collection('reservas').where('redsysOrder', '==', order).limit(1).get();
    if (!found.empty) ref = found.docs[0].ref;
  }
  if (!ref) {
    console.info('redsys-notify missing-booking');
    res.status(503).send('missing-booking');
    return;
  }
  const snap = await ref.get();
  const storedAmount = String(snap.data()?.redsysAmount || '');
  const paid = paymentAuthorised(params) && storedAmount === String(params.Ds_Amount || '');
  await ref.set({
    estadoPago: paid ? 'pagada' : 'fallido',
    estado: paid ? 'confirmada' : 'pendiente',
    redsysResponse: String(params.Ds_Response || ''),
    redsysAuthCode: String(params.Ds_AuthorisationCode || ''),
    updated_time: FieldValue.serverTimestamp(),
  }, { merge: true });
  console.info(paid ? 'redsys-notify applied' : 'redsys-notify rejected');
  res.status(200).send('OK');
});
