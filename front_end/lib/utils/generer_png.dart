// lib/utils/qr_painter_util.dart
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

Future<Uint8List?> generateQrPngBytes({
  required String data,
  double sizePx = 500,
  Color color = Colors.black,
  double padding = 20,
  Color backgroundColor = Colors.white,
  bool gapless = false,
}) async {
  double totalSize = sizePx + padding;

  final painter = QrPainter(
    data: data,
    version: QrVersions.auto,
    gapless: gapless, // <-- utilise ton paramètre au lieu de true
    dataModuleStyle: QrDataModuleStyle(
      dataModuleShape: QrDataModuleShape.circle, // modules ronds
      color: color, // <-- utilise le paramètre
    ),
    eyeStyle: QrEyeStyle(eyeShape: QrEyeShape.square, color: color),
  );

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final size = Size(sizePx, sizePx);
  final paint = Paint()..color = backgroundColor;
  canvas.drawRect(Rect.fromLTWH(0, 0, totalSize, totalSize), paint);

  canvas.translate(padding / 2, padding / 2);

  // Peindre le QR sur le canvas
  painter.paint(canvas, size);

  // Convertir en image
  final picture = recorder.endRecording();
  final ui.Image image = await picture.toImage(
    totalSize.toInt(),
    totalSize.toInt(),
  );

  // Convertir en PNG bytes
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  return byteData?.buffer.asUint8List();
}
