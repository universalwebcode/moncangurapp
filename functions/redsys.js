const crypto = require('crypto');

const PRODUCTION_URL = 'https://sis.redsys.es/sis/realizarPago';
const TEST_URL = 'https://sis-t.redsys.es:25443/sis/realizarPago';

function zeroPad(buffer) {
  const extra = (8 - (buffer.length % 8)) % 8;
  if (extra === 0) return buffer;
  return Buffer.concat([buffer, Buffer.alloc(extra, 0)]);
}

function diversify(order, secret) {
  const key = Buffer.from(secret, 'base64');
  if (key.length !== 24) {
    throw new Error('bad-key');
  }
  const cipher = crypto.createCipheriv('des-ede3-cbc', key, Buffer.alloc(8, 0));
  cipher.setAutoPadding(false);
  const data = zeroPad(Buffer.from(String(order), 'utf8'));
  return Buffer.concat([cipher.update(data), cipher.final()]);
}

function sign(merchantParametersBase64, order, secret) {
  return crypto.createHmac('sha256', diversify(order, secret)).update(merchantParametersBase64).digest('base64');
}

// Current Redsys notices use HMAC_SHA512_V2. The key is the first 16 characters
// of the secret, not the 3DES key used by the older HMAC_SHA256_V1 requests.
function signSha512(merchantParametersBase64, order, secret) {
  const text = String(secret);
  const key = Buffer.from(text.length >= 16 ? text.slice(0, 16) : text.padEnd(16, '0'), 'utf8');
  const cipher = crypto.createCipheriv('aes-128-cbc', key, Buffer.alloc(16, 0));
  const diversified = Buffer.concat([cipher.update(String(order), 'utf8'), cipher.final()]).toString('base64');
  return crypto.createHmac('sha512', diversified).update(merchantParametersBase64).digest('base64');
}

function encodeParameters(params) {
  return Buffer.from(JSON.stringify(params), 'utf8').toString('base64');
}

function decodeParameters(merchantParametersBase64) {
  return JSON.parse(Buffer.from(merchantParametersBase64, 'base64').toString('utf8'));
}

function canonicalSignature(value) {
  let normalized = String(value).trim().replace(/-/g, '+').replace(/_/g, '/');
  const missing = normalized.length % 4;
  if (missing) normalized += '='.repeat(4 - missing);
  return Buffer.from(normalized, 'base64');
}

function signaturesMatch(expected, received) {
  const left = canonicalSignature(expected);
  const right = canonicalSignature(received);
  if (left.length === 0 || left.length !== right.length) return false;
  return crypto.timingSafeEqual(left, right);
}

// A form body turns "+" into a space. Base64 uses "+", so the bank signature
// only matches after those spaces are restored.
function normalizeBase64(value) {
  return String(value ?? '').trim().replace(/ /g, '+');
}

function verifyNotification(merchantParametersBase64, signature, secret) {
  const parameters = normalizeBase64(merchantParametersBase64);
  const received = normalizeBase64(signature);
  const params = decodeParameters(parameters);
  const order = params.Ds_Order || params.DS_ORDER || params.DS_MERCHANT_ORDER;
  if (!order || !received) return { ok: false, params };
  let ok = false;
  try {
    ok = signaturesMatch(sign(parameters, order, secret), received);
  } catch (error) {
    ok = false;
  }
  if (!ok) ok = signaturesMatch(signSha512(parameters, order, secret), received);
  return { ok, params };
}

function paymentAuthorised(params) {
  const code = Number.parseInt(params.Ds_Response, 10);
  return Number.isFinite(code) && code >= 0 && code <= 99;
}

// Bizum accepts Spanish mobiles only. Another prefix, such as Andorra +376,
// makes the Redsys servlet answer HTTP 500 instead of the payment page.
function bizumMobile(raw) {
  if (typeof raw !== 'string') return '';
  const compact = raw.replace(/[\s.-]/g, '');
  const withPlus = compact.startsWith('+') ? compact : (compact.startsWith('34') ? `+${compact}` : '');
  if (/^\+34[67]\d{8}$/.test(withPlus)) return withPlus;
  return '';
}

function buildPayment({ secret, order, amountCents, fuc, terminal, notifyUrl, urlOk, urlKo, method, phone, language, bookingId, description }) {
  const params = {
    DS_MERCHANT_AMOUNT: String(amountCents),
    DS_MERCHANT_ORDER: order,
    DS_MERCHANT_MERCHANTCODE: fuc,
    DS_MERCHANT_CURRENCY: '978',
    DS_MERCHANT_TRANSACTIONTYPE: '0',
    DS_MERCHANT_TERMINAL: terminal,
    DS_MERCHANT_MERCHANTURL: notifyUrl,
    DS_MERCHANT_URLOK: urlOk,
    DS_MERCHANT_URLKO: urlKo,
    DS_MERCHANT_MERCHANTNAME: 'MON CANGUR VIRTUAL',
    DS_MERCHANT_PRODUCTDESCRIPTION: description,
    DS_MERCHANT_TITULAR: 'Mon Cangur',
    DS_MERCHANT_MERCHANTDATA: bookingId,
    DS_MERCHANT_CONSUMERLANGUAGE: language,
  };
  if (method === 'bizum') {
    params.DS_MERCHANT_PAYMETHODS = 'z';
    const mobile = bizumMobile(phone);
    if (mobile) params.DS_MERCHANT_BIZUM_MOBILENUMBER = mobile;
  }
  const parameters = encodeParameters(params);
  return {
    url: process.env.REDSYS_URL || TEST_URL,
    version: 'HMAC_SHA256_V1',
    parameters,
    signature: sign(parameters, order, secret),
    order,
  };
}

module.exports = {
  PRODUCTION_URL,
  sign,
  encodeParameters,
  decodeParameters,
  verifyNotification,
  paymentAuthorised,
  bizumMobile,
  buildPayment,
};
