// picker/mobile_scanner_stub.dart
import 'package:flutter/widgets.dart';

/// Stubs minimalistes pour ne pas casser la compilation sur web/desktop.
/// N'utilisent pas la caméra : MobileScanner rend simplement SizedBox.shrink.

class MobileScannerController {
  void dispose() {}
  void toggleTorch() {}
  void switchCamera() {}
}

class Barcode {
  final String? rawValue;
  const Barcode({this.rawValue});
}

class BarcodeCapture {
  final List<Barcode> barcodes;
  BarcodeCapture(this.barcodes);
}

typedef MobileScannerDetectCallback = void Function(BarcodeCapture capture);

class MobileScanner extends StatelessWidget {
  final MobileScannerController? controller;
  final Widget? overlay;
  final MobileScannerDetectCallback? onDetect;

  MobileScanner({this.controller, this.overlay, this.onDetect, super.key}) {
    print("Desktop");
  }

  @override
  Widget build(BuildContext context) {
    // Ne fait rien sur les plateformes non-supportées — renvoie une zone vide.
    return const SizedBox.shrink();
  }
}
