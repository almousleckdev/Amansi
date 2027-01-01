import 'dart:typed_data';

import 'package:gal/gal.dart';

Future<bool> savePhoto({required Uint8List bytes, required String name}) async {
  try {
    await Gal.putImageBytes(bytes, name: name);
    return true;
  } on Object {
    return false;
  }
}
