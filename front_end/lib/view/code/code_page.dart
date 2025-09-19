import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:file_picker/file_picker.dart';

class CodePage extends StatefulWidget {
  const CodePage({super.key});

  @override
  State<CodePage> createState() => _CodePageState();
}

class _CodePageState extends State<CodePage> {
  final GlobalKey _qrKey = GlobalKey();

  Future<void> _exportAndSaveImage(String code) async {
    if (kIsWeb) {
      // Export direct non-implemented pour web dans cette version.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Export en image non supporté sur la version web (pour l\'instant).',
          ),
        ),
      );
      return;
    }

    try {
      // Récupère l'image du QR depuis le RepaintBoundary
      final boundary =
          _qrKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Impossible de récupérer le QR (boundary null)'),
          ),
        );
        return;
      }

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erreur lors de la conversion en image'),
          ),
        );
        return;
      }
      final Uint8List pngBytes = byteData.buffer.asUint8List();

      // Demander un chemin où sauvegarder (FilePicker.saveFile)
      String? outputFile = await FilePicker.platform.saveFile(
        dialogTitle: 'Enregistrer le QR en image',
        fileName: 'code_$code.png',
        // allowedExtensions et type non obligatoires ici mais tu peux les ajouter
      );

      if (outputFile == null) {
        // L'utilisateur a annulé la sauvegarde
        return;
      }

      // S'assurer que le nom de fichier a bien l'extension .png
      if (!outputFile.toLowerCase().endsWith('.png')) {
        outputFile = '$outputFile.png';
      }

      final file = File(outputFile);
      await file.writeAsBytes(pngBytes);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Image sauvegardée : $outputFile')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de l\'export image: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final code = ModalRoute.of(context)!.settings.arguments as String;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Votre code'),
        actions: [
          IconButton(
            icon: const Icon(Icons.image_outlined),
            onPressed: () => _exportAndSaveImage(code),
            tooltip: 'Exporter en image',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text('Code reçu :', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            SelectableText(
              code,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            RepaintBoundary(
              key: _qrKey,
              child: QrImageView(
                data: code,
                version: QrVersions.auto,
                size: 200.0,
                // backgroundColor / gapless / embeddedImage peuvent être ajoutés si besoin
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              icon: const Icon(Icons.image_outlined),
              label: const Text('Exporter en image (PNG)'),
              onPressed: () => _exportAndSaveImage(code),
            ),
          ],
        ),
      ),
    );
  }
}
