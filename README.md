# CodeSnap Dart FFI bindings

Dart bindings for the Rust [`codesnap`](https://github.com/codesnap-rs/codesnap) library. The project wraps the native renderer with a small FFI layer (`native/codesnap-ffi`) and exposes a Dart API (`lib/codesnap_dart.dart`) for generating PNG snapshots from CodeSnap JSON configurations.

## Prerequisites

- Dart SDK (see `pubspec.yaml` for the required version)
- Rust toolchain with `cargo`
- `make`
- `cbindgen` (install with `cargo install cbindgen`)

## Working with the native bindings

Regenerate the headers and Dart bindings after touching the Rust wrapper:

```bash
# Build the Rust crate (generates libcodesnap_ffi for your platform)
cargo build --release --manifest-path native/codesnap-ffi/Cargo.toml

# Generate the C header + Dart bindings
make codegen
```

This updates the generated artifacts:

- `native/generated/codesnap_ffi.h` — C header emitted by `cbindgen`
- `lib/src/ffi/generated/codesnap_bindings.dart` — Dart FFI bindings from `ffigen`

These files are committed so the package works out of the box; never edit them by hand.

To run static checks and tests:

```bash
dart analyze
dart test
```

## Updating the Rust dependency

The wrapper crate depends on the latest CodeSnap via a git dependency. To refresh it to the newest commit on `main`:

```bash
cargo update -p codesnap --manifest-path native/codesnap-ffi/Cargo.toml
```

Commit the resulting `Cargo.lock` change so everyone stays on the same revision of CodeSnap.

## Continuous integration

GitHub Actions build the native library for macOS, Linux, and Windows on every push and pull request. The workflow lives in `.github/workflows/native-build.yml` and uploads the produced `.dylib`, `.so`, or `.dll` as build artifacts.

## Example snapshot configuration

```json
{
  "print_eggs": false,
  "snapshot_config": {
    "theme": "candy",
    "window": {
      "mac_window_bar": true,
      "shadow": { "radius": 20, "color": "#00000040" },
      "margin": { "x": 82, "y": 82 },
      "border": { "width": 1, "color": "#ffffff30" },
      "title_config": {
        "font_family": "CaskaydiaCove Nerd Font",
        "color": "#80848b"
      }
    },
    "code_config": {
      "font_family": "CaskaydiaCove Nerd Font",
      "breadcrumbs": {
        "enable": true,
        "separator": "/",
        "color": "#80848b",
        "font_family": "CaskaydiaCove Nerd Font"
      }
    },
    "watermark": null,
    "background": {
      "start": { "x": 0, "y": 0 },
      "end": { "x": "max", "y": 0 },
      "stops": [
        { "position": 0, "color": "#6bcba5" },
        { "position": 1, "color": "#caf4c2" }
      ]
    }
  }
}
```
