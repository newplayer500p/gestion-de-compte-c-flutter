// lib/views/code_page.dart
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:frontend/utils/generer_png.dart';

class CodePage extends StatefulWidget {
  final String? codeString;
  const CodePage({super.key, this.codeString});

  @override
  State<CodePage> createState() => _CodePageState();
}

class _CodePageState extends State<CodePage> {
  Uint8List? _pngBytes;
  bool _loading = false;
  String? _error;

  Future<void> _prepareQr(String code) async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      // Ajuste sizePx selon la qualité souhaitée (ex: 600..1600)
      final bytes = await generateQrPngBytes(
        data: code,
        sizePx: 900,
        gapless: true,
        color: Colors.black,
        backgroundColor: Colors.white,
      );

      if (bytes == null) throw Exception('Échec génération image');

      setState(() {
        _pngBytes = bytes;
      });
    } catch (e) {
      setState(() {
        _error = 'Erreur génération QR: $e';
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _exportAndSaveImage(String code) async {
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Export non supporté sur web (pour l\'instant).'),
        ),
      );
      return;
    }

    try {
      if (_pngBytes == null) {
        await _prepareQr(code);
      }

      if (_pngBytes == null) throw Exception('Image non générée');

      String? outputFile = await FilePicker.platform.saveFile(
        dialogTitle: 'Enregistrer le QR en image',
        fileName: 'code_$code.png',
      );

      if (outputFile == null) return; // annulation

      if (!outputFile.toLowerCase().endsWith('.png')) {
        outputFile = '$outputFile.png';
      }

      final file = File(outputFile);
      await file.writeAsBytes(_pngBytes!);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Image sauvegardée : $outputFile')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Erreur lors de l'export : $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final code =
        widget.codeString ??
        ModalRoute.of(context)!.settings.arguments as String;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Votre code'),
        actions: [
          IconButton(
            icon: const Icon(Icons.image_outlined),
            tooltip: 'Exporter en image',
            onPressed: () => _exportAndSaveImage(code),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              'Numero de compte :',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            SelectableText(
              code,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            FutureBuilder(
              future: _pngBytes == null ? _prepareQr(code) : null,
              builder: (context, snap) {
                if (_loading) return const CircularProgressIndicator();
                if (_error != null) {
                  return Text(
                    _error!,
                    style: const TextStyle(color: Colors.red),
                  );
                }
                if (_pngBytes != null) {
                  return ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 360),
                    child: Image.memory(_pngBytes!),
                  );
                }
                return const SizedBox.shrink();
              },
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
