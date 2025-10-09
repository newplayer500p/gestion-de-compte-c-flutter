// utils/qr_exporter_web.dart
import 'dart:typed_data';
import 'dart:html' as html;
import 'package:flutter/material.dart';

Future<void> saveQRCode(
  BuildContext context,
  String code,
  Uint8List pngBytes,
) async {
  try {
    // Créer un Blob avec le type MIME approprié
    final blob = html.Blob([pngBytes], 'image/png');
    final url = html.Url.createObjectUrlFromBlob(blob);

    // Créer un élément anchor pour le téléchargement
    final anchor =
        html.AnchorElement(href: url)
          ..download = 'code_$code.png'
          ..style.display = 'none';

    // Ajouter l'élément au DOM
    html.document.body?.children.add(anchor);

    // Déclencher le téléchargement
    anchor.click();

    // Nettoyer
    html.document.body?.children.remove(anchor);
    html.Url.revokeObjectUrl(url);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("QR Code téléchargé (code_$code.png)")),
    );
  } catch (e) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Erreur pendant l'export Web : $e")));
  }
}
