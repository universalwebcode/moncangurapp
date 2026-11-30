import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../services/redsys_payment.dart';
import '../services/redsys_webview_platform.dart';

enum RedsysCheckoutResult { paid, declined, unavailable }

class RedsysCheckoutScreen extends StatefulWidget {
  const RedsysCheckoutScreen({required this.form, required this.title, super.key});

  final RedsysForm form;
  final String title;

  @override
  State<RedsysCheckoutScreen> createState() => _RedsysCheckoutScreenState();
}

class _RedsysCheckoutScreenState extends State<RedsysCheckoutScreen> {
  late final WebViewController _controller;
  var _closed = false;

  @override
  void initState() {
    super.initState();
    ensureRedsysWebView();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFFFAF8F5))
      ..setUserAgent(
        'Mozilla/5.0 (Linux; Android 14; Mobile) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Mobile Safari/537.36',
      )
      ..addJavaScriptChannel(
        'MonCangur',
        onMessageReceived: (message) {
          if (message.message == 'paid') _close(RedsysCheckoutResult.paid);
          if (message.message == 'declined') _close(RedsysCheckoutResult.declined);
        },
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            if (!_isResult(request.url)) return NavigationDecision.navigate;
            _finishIfDone(request.url);
            return NavigationDecision.prevent;
          },
          onPageStarted: _finishIfDone,
          onPageFinished: _finishIfDone,
          onUrlChange: (change) => _finishIfDone(change.url ?? ''),
          onHttpError: (error) {
            final code = error.response?.statusCode ?? 0;
            final path = error.request?.uri.path ?? '';
            if (code >= 500 && path.contains('realizarPago')) _close(RedsysCheckoutResult.unavailable);
          },
        ),
      )
      ..loadHtmlString(_autoPost(widget.form), baseUrl: '$hostedPaymentOrigin/');
  }

  bool _isResult(String url) => url.contains('pago-ok.html') || url.contains('pago-ko.html');

  void _finishIfDone(String url) {
    if (!_isResult(url)) return;
    _close(url.contains('pago-ok.html') ? RedsysCheckoutResult.paid : RedsysCheckoutResult.declined);
  }

  void _close(RedsysCheckoutResult result) {
    if (_closed || !mounted) return;
    _closed = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop(result);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF8F5),
        foregroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        title: Text(widget.title, style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 18)),
      ),
      body: WebViewWidget(controller: _controller),
    );
  }
}

String _autoPost(RedsysForm form) {
  String esc(String value) {
    return value.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');
  }

  return '''
<!DOCTYPE html>
<html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"></head>
<body style="margin:0;background:#faf8f5">
<form id="pay" method="POST" action="${esc(form.url)}">
<input type="hidden" name="Ds_SignatureVersion" value="${esc(form.version)}">
<input type="hidden" name="Ds_MerchantParameters" value="${esc(form.parameters)}">
<input type="hidden" name="Ds_Signature" value="${esc(form.signature)}">
</form>
<script>document.getElementById('pay').submit();</script>
</body></html>
''';
}
