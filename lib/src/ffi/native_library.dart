import 'dart:ffi' as ffi;
import 'dart:io';
import 'dart:typed_data';

import 'package:ffi/ffi.dart' as ffi_helpers;

import 'generated/codesnap_bindings.dart';

/// Exception thrown when the native CodeSnap library returns an error code.
class CodesnapNativeException implements Exception {
  CodesnapNativeException(this.code, this.message);

  /// Native error code returned by the Rust library.
  final int code;

  /// Human readable error message coming from the Rust layer.
  final String message;

  @override
  String toString() =>
      'CodesnapNativeException(code: $code, message: $message)';
}

/// Thin wrapper around the generated FFI bindings.
class CodesnapNativeLibrary {
  CodesnapNativeLibrary._(this._bindings);

  factory CodesnapNativeLibrary({
    String? libraryPath,
    ffi.DynamicLibrary? dynamicLibrary,
  }) {
    final dylib = dynamicLibrary ?? _openDynamicLibrary(libraryPath);
    final bindings = CodesnapBindings(dylib);
    return CodesnapNativeLibrary._(bindings);
  }

  final CodesnapBindings _bindings;

  /// Generates a PNG snapshot for the provided CodeSnap JSON configuration.
  Uint8List generatePng(String configJson) {
    final arena = ffi_helpers.Arena();
    try {
      final configPtr = configJson
          .toNativeUtf8(allocator: arena)
          .cast<ffi.Char>();
      final result = _bindings.codesnap_generate_png(configPtr);
      try {
        if (result.code != 0) {
          final message = _readErrorMessage(result.error);
          throw CodesnapNativeException(result.code, message);
        }

        final buffer = result.data;
        if (buffer.data == ffi.nullptr || buffer.len == 0) {
          return Uint8List(0);
        }

        final bytes = buffer.data.asTypedList(buffer.len);
        // Copy data into a Dart-managed list before releasing native memory.
        return Uint8List.fromList(bytes);
      } finally {
        _bindings.codesnap_free_result(result);
      }
    } finally {
      arena.releaseAll();
    }
  }

  String _readErrorMessage(ffi.Pointer<ffi.Char> ptr) {
    if (ptr == ffi.nullptr) {
      return 'Unknown CodeSnap error';
    }

    return ffi_helpers.Utf8Pointer(ptr.cast<ffi_helpers.Utf8>()).toDartString();
  }
}

ffi.DynamicLibrary _openDynamicLibrary(String? libraryPath) {
  if (libraryPath != null) {
    return ffi.DynamicLibrary.open(libraryPath);
  }

  if (Platform.isIOS || Platform.isMacOS) {
    return ffi.DynamicLibrary.open('libcodesnap_ffi.dylib');
  }

  if (Platform.isAndroid || Platform.isLinux) {
    return ffi.DynamicLibrary.open('libcodesnap_ffi.so');
  }

  if (Platform.isWindows) {
    return ffi.DynamicLibrary.open('codesnap_ffi.dll');
  }

  if (Platform.isFuchsia) {
    return ffi.DynamicLibrary.process();
  }

  throw UnsupportedError('Unsupported platform: ${Platform.operatingSystem}');
}
