import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class ProtocolWebViewPage extends StatefulWidget {
  const ProtocolWebViewPage({
    super.key,
    required this.title,
    required this.url,
  });

  final String title;
  final String url;

  @override
  State<ProtocolWebViewPage> createState() => _ProtocolWebViewPageState();
}

class _ProtocolWebViewPageState extends State<ProtocolWebViewPage> {
  late final WebViewController _toolRoomProtocolController;

  @override
  void initState() {
    super.initState();
    _toolRoomProtocolController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: WebViewWidget(controller: _toolRoomProtocolController),
      ),
    );
  }
}
