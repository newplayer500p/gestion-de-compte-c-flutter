// utils/qr_exporter.dart
import 'dart:typed_data';
import 'package:flutter/material.dart';

// Import conditionnel correct (les noms de fichiers doivent correspondre)
import 'qr_export_io.dart' if (dart.library.html) 'qr_export_web.dart';

import 'package:frontend/utils/generer_png.dart';

class QRExporter {
  static Future<void> exportQRCode({
    required BuildContext context,
    required String code,
    required Future<Uint8List?> Function() generateQRFunction,
  }) async {
    try {
      final pngBytes = await generateQRFunction();
      if (pngBytes == null) throw Exception('Image non générée');

      // Délégué aux implémentations spécifiques (web ou io)
      await saveQRCode(context, code, pngBytes);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Erreur lors de l'export : $e")));
    }
  }

  static Future<Uint8List?> generateQRImage(
    String code, {
    double sizePx = 400,
    double padding = 20,
    Color color = Colors.black,
    Color backgroundColor = Colors.white,
    bool gapless = true,
  }) async {
    // ⚠️ On ne modifie pas la génération : qualité conservée
    return await generateQrPngBytes(
      data: code,
      sizePx: sizePx,
      gapless: gapless,
      color: color,
      padding: padding,
      backgroundColor: backgroundColor,
    );
  }
}
