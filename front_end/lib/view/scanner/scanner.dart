// lib/ecrans/scanner/qr_picker_or_scan_page.dart
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';
import 'qr_scanner_page.dart'; // ta page existante pour scanner caméra

class QrPickerOrScanPage extends StatefulWidget {
  const QrPickerOrScanPage({super.key});

  @override
  State<QrPickerOrScanPage> createState() => _QrPickerOrScanPageState();
}

class _QrPickerOrScanPageState extends State<QrPickerOrScanPage> {
  final BarcodeScanner _barcodeScanner = BarcodeScanner();
  bool _processing = false;

  @override
  void dispose() {
    _barcodeScanner.close();
    super.dispose();
  }

  Future<void> _pickImageAndScan() async {
    if (_processing) return;
    setState(() => _processing = true);

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['png', 'jpg', 'jpeg'],
        withData: kIsWeb,
      );

      if (result == null || result.files.isEmpty) {
        setState(() => _processing = false);
        return;
      }

      final picked = result.files.first;

      // --- Web ---
      if (kIsWeb && picked.bytes != null) {
        final bytes = picked.bytes!;
        final code = await _detectFromImageBytes(bytes);
        if (code != null) {
          Navigator.of(context).pop(code);
          return;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Aucun QR trouvé dans l\'image')),
          );
        }
      }

      // --- Mobile/Desktop ---
      final path = picked.path;
      if (path == null) {
        setState(() => _processing = false);
        return;
      }

      final code = await _detectFromFilePath(path);
      if (code != null) {
        Navigator.of(context).pop(code);
        return;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Aucun QR trouvé dans l\'image')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Erreur: $e')));
    } finally {
      setState(() => _processing = false);
    }
  }

  Future<String?> _detectFromFilePath(String path) async {
    final inputImage = InputImage.fromFilePath(path);
    final barcodes = await _barcodeScanner.processImage(inputImage);
    if (barcodes.isEmpty) return null;
    for (final b in barcodes) {
      if (b.rawValue != null) return b.rawValue;
    }
    return null;
  }

  Future<String?> _detectFromImageBytes(Uint8List bytes) async {
    final tmpDir = await getTemporaryDirectory();
    final file =
        await File(
          '${tmpDir.path}/tmp_qr_${DateTime.now().millisecondsSinceEpoch}.png',
        ).create();
    await file.writeAsBytes(bytes);
    final code = await _detectFromFilePath(file.path);
    try {
      await file.delete();
    } catch (_) {}
    return code;
  }

  void _openCameraScanner() async {
    final code = await Navigator.of(
      context,
    ).push<String>(MaterialPageRoute(builder: (_) => const QRScannerPage()));
    if (code != null && code.isNotEmpty) {
      Navigator.of(context).pop(code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isMobile = !kIsWeb && (Platform.isAndroid || Platform.isIOS);
    return Scaffold(
      appBar: AppBar(title: const Text('Scanner ou importer une image')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (isMobile) ...[
              ElevatedButton.icon(
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Scanner avec la caméra'),
                onPressed: _openCameraScanner,
              ),
              const SizedBox(height: 12),
            ],
            ElevatedButton.icon(
              icon: const Icon(Icons.image),
              label: const Text('Importer une image'),
              onPressed: _pickImageAndScan,
            ),
            const SizedBox(height: 20),
            if (_processing) const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
