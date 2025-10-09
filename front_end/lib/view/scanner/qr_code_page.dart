// lib/views/qr_code_page.dart
import 'dart:typed_data';
import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;

import 'package:flutter/material.dart';
import 'picker/mobile_scanner_plateforme.dart'
    show MobileScanner, MobileScannerController, BarcodeCapture;
import 'picker/image_picker_plateforme.dart' show pickImageBytes;

// fonction qui scanne Uint8List et retourne String? (12 chiffres ou autre)
import './qr_image_picker.dart' show scanQRCodeFromBytes;

class QrCodePage extends StatefulWidget {
  const QrCodePage({super.key});

  @override
  State<QrCodePage> createState() => _QrCodePageState();
}

class _QrCodePageState extends State<QrCodePage> {
  bool _loading = false;
  String? _statusMessage;
  Uint8List? _previewImage;

  bool get _isDesktopOrWeb {
    if (kIsWeb) return true;
    return [
      TargetPlatform.windows,
      TargetPlatform.linux,
      TargetPlatform.macOS,
    ].contains(defaultTargetPlatform);
  }

  bool get _isMobile {
    return !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
  }

  @override
  void initState() {
    super.initState();
    if (_isDesktopOrWeb) {
      // delay slightly to allow build to finish
      WidgetsBinding.instance.addPostFrameCallback((_) => _pickAndScanImage());
    }
  }

  // ----------- Utilities ----------
  Future<void> _pickAndScanImage() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _statusMessage = 'Ouverture du sélecteur...';
    });

    try {
      final Uint8List? bytes = await pickImageBytes();
      if (bytes == null) {
        // utilisateur a annulé
        if (mounted) {
          setState(() {
            _loading = false;
            _statusMessage = 'Sélection annulée';
          });
        }
        return;
      }

      if (mounted) {
        setState(() {
          _previewImage = bytes;
          _statusMessage = 'Analyse de l\'image...';
        });
      }

      final String? found = await scanQRCodeFromBytes(bytes);
      if (!mounted) return;

      setState(() {
        _loading = false;
      });

      if (found != null && found.isNotEmpty) {
        // retourne la valeur (pop)
        Navigator.of(context).pop(found);
      } else {
        setState(() {
          _statusMessage = 'Aucun code valide détecté dans l\'image.';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _statusMessage = 'Erreur lors du scan : $e';
      });
    }
  }

  void showMessage(String? message) {
    if (message == null || message.isEmpty) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  // ---------- UI ----------
  @override
  Widget build(BuildContext context) {
    // Si Desktop/Web : on affiche juste le status + preview (picker auto lancé)
    if (_isDesktopOrWeb) {
      return Scaffold(
        appBar: AppBar(title: const Text('Scanner QR (image)')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                if (_loading) const LinearProgressIndicator(),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _loading ? null : _pickAndScanImage,
                  icon: const Icon(Icons.image),
                  label: const Text('Choisir une image'),
                ),
                const SizedBox(height: 12),
                if (_previewImage != null)
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 350),
                    child: Image.memory(_previewImage!),
                  ),
                const SizedBox(height: 12),
                if (_statusMessage != null) SelectableText(_statusMessage!),
                const SizedBox(height: 12),
                const Text(
                  'Astuce : choisissez une image nette contenant le QR code.',
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Mobile UI : choix entre scanner ou importer
    return Scaffold(
      appBar: AppBar(title: const Text('QR Code (Scanner / Image)')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.qr_code_scanner),
                    label: const Text('Scanner (Caméra)'),
                    onPressed: () async {
                      final code = await _openCameraScanner();
                      // si code non null et non vide -> retourne au parent
                      if (code != null && code.isNotEmpty) {
                        showMessage('Code scanné : $code');
                        // renvoie le code à l'écran qui a ouvert QrCodePage
                        Navigator.of(context).pop(code);
                      } else {
                        // annulation ou pas de code
                        showMessage('Aucun code reçu');
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Importer image'),
                    onPressed: _loading ? null : _pickAndScanImage,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_statusMessage != null) Text(_statusMessage!),
            const SizedBox(height: 12),
            Expanded(
              child: Stack(
                children: [
                  // Preview area (image or camera preview)
                  if (_previewImage != null)
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 400),
                        child: Image.memory(_previewImage!),
                      ),
                    )
                  else
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.photo, size: 64),
                          SizedBox(height: 8),
                          Text('Aucune image sélectionnée'),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Si vous choisissez "Scanner", la caméra s\'ouvrira pour détecter le QR.',
            ),
          ],
        ),
      ),
    );
  }

  // Renvoie un String? (null si annulation ou pas mobile)
  Future<String?> _openCameraScanner() async {
    if (!_isMobile) return null;

    // crée un controller local pour cette session
    final localController = MobileScannerController();

    // ouvre la route et attends le résultat
    final result = await Navigator.of(context).push<String?>(
      MaterialPageRoute(
        builder: (_) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Scanner QR (Caméra)'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.flash_on),
                  onPressed: () => localController.toggleTorch(),
                ),
                IconButton(
                  icon: const Icon(Icons.flip_camera_android),
                  onPressed: () => localController.switchCamera(),
                ),
              ],
            ),
            body: _CameraScannerBody(controller: localController),
          );
        },
      ),
    );

    // result est soit le code String, soit null si l'utilisateur a fermé
    return result;
  }
}

class _CameraScannerBody extends StatefulWidget {
  final MobileScannerController controller;
  const _CameraScannerBody({required this.controller, Key? key})
    : super(key: key);

  @override
  State<_CameraScannerBody> createState() => _CameraScannerBodyState();
}

class _CameraScannerBodyState extends State<_CameraScannerBody> {
  bool _localScanned = false;

  void _onDetect(BarcodeCapture capture) {
    if (_localScanned) return;

    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final code = barcodes.first.rawValue;
    if (code == null || code.isEmpty) return;

    // Empêche plusieurs détections rapprochées
    setState(() => _localScanned = true);

    // Ferme la route en renvoyant le code
    Navigator.of(context).pop(code);
  }

  @override
  void dispose() {
    // On s'assure de libérer le controller local
    widget.controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MobileScanner(
      controller: widget.controller,
      overlay: Container(
        decoration: BoxDecoration(
          color: Colors.transparent,
          border: Border.all(color: Colors.blueAccent, width: 5.0),
        ),
      ),
      onDetect: _onDetect,
    );
  }
}
