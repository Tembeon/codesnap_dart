CBINDGEN ?= cbindgen
FFIGEN ?= dart run ffigen
RUST_CRATE_DIR := native/codesnap-ffi
HEADER_OUT := native/generated/codesnap_ffi.h
BINDINGS_OUT := lib/src/ffi/generated/codesnap_bindings.dart

.PHONY: codegen header dart-bindings ensure-dirs

codegen: dart-bindings

header: ensure-dirs
	$(CBINDGEN) \
		--config $(RUST_CRATE_DIR)/cbindgen.toml \
		--crate codesnap_ffi \
		$(RUST_CRATE_DIR) \
		--output $(HEADER_OUT)

dart-bindings: header
	$(FFIGEN) --config ffigen.yaml

ensure-dirs:
	mkdir -p $(dir $(HEADER_OUT))
	mkdir -p $(dir $(BINDINGS_OUT))
