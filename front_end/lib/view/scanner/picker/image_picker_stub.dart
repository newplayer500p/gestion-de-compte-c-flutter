import 'dart:typed_data';
import 'package:image_picker_web/image_picker_web.dart';

Future<Uint8List?> pickImageBytes() async {
  // renvoie Uint8List? (null si annulation)
  final bytes = await ImagePickerWeb.getImageAsBytes();
  return bytes;
}
