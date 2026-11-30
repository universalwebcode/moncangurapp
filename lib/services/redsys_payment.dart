import 'package:cloud_functions/cloud_functions.dart';

/// Return pages for the bank live on hosting. The phone has no browser origin.
const hostedPaymentOrigin = 'https://moncangur.web.app';

/// Spanish Bizum mobile, or empty. Andorra numbers are left blank so Redsys
/// asks for the phone instead of crashing.
String bizumMobile(String raw) {
  final compact = raw.replaceAll(RegExp(r'[\s.-]'), '');
  final withPlus = compact.startsWith('+')
      ? compact
      : (compact.startsWith('34') ? '+$compact' : '');
  if (RegExp(r'^\+34[67]\d{8}$').hasMatch(withPlus)) return withPlus;
  return '';
}

class RedsysForm {
  const RedsysForm({
    required this.url,
    required this.version,
    required this.parameters,
    required this.signature,
    required this.order,
  });

  final String url;
  final String version;
  final String parameters;
  final String signature;
  final String order;
}

String _text(Map<String, dynamic> data, List<String> keys) {
  for (final key in keys) {
    final value = data[key];
    if (value is String && value.isNotEmpty) return value;
  }
  return '';
}

class RedsysPayment {
  const RedsysPayment();

  Future<RedsysForm> create({
    required String bookingId,
    required int amountCents,
    required String method,
    required String origin,
    String phone = '',
    String lang = 'ca',
  }) async {
    final result = await FirebaseFunctions.instanceFor(region: 'us-central1').httpsCallable('crearPago').call({
      'bookingId': bookingId,
      'idReserva': bookingId,
      'importeCentimos': amountCents,
      'method': method,
      'origin': origin,
      'phone': phone,
      'lang': lang,
    });
    final data = Map<String, dynamic>.from(result.data as Map);
    final url = _text(data, ['url', 'urlRedsys']);
    final version = _text(data, ['version', 'Ds_SignatureVersion']);
    final parameters = _text(data, ['parameters', 'Ds_MerchantParameters']);
    final signature = _text(data, ['signature', 'Ds_Signature']);
    if (url.isEmpty || version.isEmpty || parameters.isEmpty || signature.isEmpty) {
      throw FirebaseFunctionsException(code: 'internal', message: 'payment-form');
    }
    return RedsysForm(
      url: url,
      version: version,
      parameters: parameters,
      signature: signature,
      order: data['order'] is String ? data['order'] as String : '',
    );
  }
}
