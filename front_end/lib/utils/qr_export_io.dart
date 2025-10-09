// utils/qr_exporter_io.dart
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

/// Sauvegarde cross-platform (desktop -> saveFile dialog ; mobile -> choisir dossier)
Future<void> saveQRCode(
  BuildContext context,
  String code,
  Uint8List pngBytes,
) async {
  try {
    // Desktop: on peut utiliser saveFile (Windows/Mac/Linux)
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      String? outputFile = await FilePicker.platform.saveFile(
        dialogTitle: 'Enregistrer le QR en image',
        fileName: 'code_$code.png',
      );

      if (outputFile == null) return; // annulé

      if (!outputFile.toLowerCase().endsWith('.png')) {
        outputFile = '$outputFile.png';
      }

      final file = File(outputFile);
      await file.writeAsBytes(pngBytes);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Image sauvegardée : $outputFile')),
      );
      return;
    }

    // Mobile (Android/iOS) : demander un dossier puis écrire le fichier
    if (Platform.isAndroid || Platform.isIOS) {
      // getDirectoryPath ouvre un sélecteur de dossier (SAF sur Android)
      String? selectedDir = await FilePicker.platform.getDirectoryPath(
        dialogTitle: 'Choisir un dossier de destination',
      );

      if (selectedDir != null && selectedDir.isNotEmpty) {
        final filePath = p.join(selectedDir, 'code_$code.png');
        final file = File(filePath);
        await file.writeAsBytes(pngBytes);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Image sauvegardée : $filePath')),
        );
        return;
      }

      // Si annulation ou getDirectoryPath non disponible -> fallback vers Documents de l'app
      final appDir = await getApplicationDocumentsDirectory();
      final fallbackPath = p.join(appDir.path, 'code_$code.png');
      final fallbackFile = File(fallbackPath);
      await fallbackFile.writeAsBytes(pngBytes);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Image sauvegardée dans le dossier de l\'application : $fallbackPath',
          ),
        ),
      );
      return;
    }

    // Autres plateformes : simple fallback
    final dir = await getApplicationDocumentsDirectory();
    final fallback = File(p.join(dir.path, 'code_$code.png'));
    await fallback.writeAsBytes(pngBytes);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Image sauvegardée : ${fallback.path}')),
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Erreur pendant la sauvegarde : $e")),
    );
  }
}
