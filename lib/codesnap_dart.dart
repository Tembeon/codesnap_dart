export 'src/ffi/native_library.dart'
    show CodesnapNativeException, CodesnapNativeLibrary;

import 'dart:typed_data';

import 'src/ffi/native_library.dart';

/// High level convenience wrapper around the native CodeSnap bindings.
class Codesnap {
  Codesnap({String? libraryPath})
    : _native = CodesnapNativeLibrary(libraryPath: libraryPath);

  final CodesnapNativeLibrary _native;

  /// Generates a PNG snapshot using the JSON configuration accepted by CodeSnap.
  Uint8List generatePngFromJson(String configJson) =>
      _native.generatePng(configJson);
}
