import 'package:flutter/material.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';

class QrScannerPage extends StatefulWidget {
  final void Function(String scannedValue) onScanned;

  const QrScannerPage({super.key, required this.onScanned});

  @override
  State<QrScannerPage> createState() => _QrScannerPageState();
}

class _QrScannerPageState extends State<QrScannerPage> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? controller;
  bool hasScanned = false; // ✅ Prevent multiple scans

  @override
  void reassemble() {
    super.reassemble();
    // Handle hot reloads and platform quirks
    if (controller != null) {
      if (Theme.of(context).platform == TargetPlatform.android) {
        controller!.pauseCamera();
      }
      controller!.resumeCamera();
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _onQRViewCreated(QRViewController qrController) {
    controller = qrController;

    qrController.scannedDataStream.listen((scanData) {
      final value = scanData.code ?? '';

      if (value.isNotEmpty && !hasScanned) {
        hasScanned = true; // ✅ Avoid multiple triggers
        controller?.pauseCamera(); // stop scanning further
        widget.onScanned(value); // callback to AssignHelmetPage
        Navigator.pop(context, value); // close scanner
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Scan Helmet QR")),
      body: QRView(
        key: qrKey,
        onQRViewCreated: _onQRViewCreated,
        overlay: QrScannerOverlayShape(
          borderColor: Colors.blue,
          borderRadius: 10,
          borderLength: 30,
          borderWidth: 10,
          cutOutSize: 250,
        ),
      ),
    );
  }
}
