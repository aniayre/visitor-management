import 'package:flutter/material.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';
import 'services.dart';
import 'visitordetail.dart';

class QRScannerPlusPage extends StatefulWidget {
  final Services services;
  const QRScannerPlusPage({super.key, required this.services});

  @override
  State<QRScannerPlusPage> createState() => _QRScannerPlusPageState();
}

class _QRScannerPlusPageState extends State<QRScannerPlusPage> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? controller;
  bool _isProcessing = false;

  void _onQRViewCreated(QRViewController ctrl) {
    controller = ctrl;
    controller!.scannedDataStream.listen((scanData) async {
      if (_isProcessing) return;
      _isProcessing = true;

      final token = scanData.code;
      if (token != null && token.isNotEmpty) {
        try {
          final visitor = await widget.services.getVisitorByQR(token);
          if (visitor != null && mounted) {
            Navigator.pop(context); // close scanner
            await showDialog(
              context: context,
              builder: (_) => VisitorDetailModal(
                visitor: visitor,
                services: widget.services,
                qrToken: token,
              ),
            );
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Visitor not found')),
              );
            }
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error: $e')),
            );
          }
        } finally {
          _isProcessing = false;
        }
      }
    });
  }

  @override
  void reassemble() {
    super.reassemble();
    if (controller != null) {
      if (Theme.of(context).platform == TargetPlatform.android) {
        controller!.pauseCamera();
      }
      controller!.resumeCamera();
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan QR')),
      body: QRView(
        key: qrKey,
        onQRViewCreated: _onQRViewCreated,
        overlay: QrScannerOverlayShape(
          borderColor: Colors.blueAccent,
          borderRadius: 16,
          borderLength: 30,
          borderWidth: 8,
          cutOutSize: 250,
        ),
      ),
    );
  }
}
