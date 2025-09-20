import 'dart:typed_data';
import 'dart:developer' as developer;
import 'package:image/image.dart' as img;
import 'package:zxing2/qrcode.dart';

Future<String?> scanQRCodeFromBytes(Uint8List bytes) async {
  try {
    final decoded0 = img.decodeImage(bytes);
    if (decoded0 == null) {
      developer.log('decodeImage returned null');
      return null;
    }

    img.Image decoded = img.bakeOrientation(decoded0);

    // ✅ Flatten RGBA sur fond blanc si image avec alpha
    if (decoded.numChannels == 4) {
      final background = img.Image(
        width: decoded.width,
        height: decoded.height,
      );
      img.fill(
        background,
        color: img.ColorUint8.rgb(255, 255, 255),
      ); // Remplit en blanc
      img.compositeImage(background, decoded);
    }

    // Génération des variantes (resize + grayscale + rotation)
    final variants = <img.Image>[decoded];
    variants.add(img.grayscale(decoded));
    variants.add(img.copyRotate(decoded, angle: 90));
    variants.add(img.copyRotate(decoded, angle: 180));
    variants.add(img.copyRotate(decoded, angle: 270));

    for (final variant in variants) {
      // Conversion en Int32List pour ZXing
      final rgba = variant.getBytes(order: img.ChannelOrder.rgba);
      final pixels = Int32List(variant.width * variant.height);

      for (int i = 0, j = 0; i < pixels.length; i++, j += 4) {
        final r = rgba[j] & 0xFF;
        final g = rgba[j + 1] & 0xFF;
        final b = rgba[j + 2] & 0xFF;
        // ⚠️ ignorer alpha, forcer opaque
        pixels[i] = (0xFF << 24) | (r << 16) | (g << 8) | b;
      }

      final source = RGBLuminanceSource(variant.width, variant.height, pixels);

      final bitmap = BinaryBitmap(GlobalHistogramBinarizer(source));
      final reader = QRCodeReader();

      try {
        final result = reader.decode(bitmap);
        if (result.text.isNotEmpty) {
          return result.text;
        }
      } catch (_) {
        // ignore et on teste la prochaine variante
      }
    }

    return null; // rien trouvé
  } catch (e, st) {
    developer.log('Error in scanQRCodeFromBytes: $e\n$st');
    return null;
  }
}
