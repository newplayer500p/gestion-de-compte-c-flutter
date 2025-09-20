import 'package:flutter/material.dart';
import 'dart:async';

// Stub du controller
class MobileScannerController {
  Future<void> dispose() async {}
  Future<void> start() async {}
  Future<void> toggleTorch() async {}
  Future<void> switchCamera() async {}
}

// Stub du scanner widget
class MobileScanner extends StatelessWidget {
  final MobileScannerController? controller;
  final Widget? overlay;
  final Function(dynamic)? onDetect;

  const MobileScanner({
    this.controller,
    this.overlay,
    this.onDetect,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Scanner non disponible sur cette plateforme'),
    );
  }
}

// Stub pour BarcodeCapture
class BarcodeCapture {
  final List<Barcode> barcodes = [];
}

class Barcode {
  final String? rawValue;
  Barcode({this.rawValue});
}
