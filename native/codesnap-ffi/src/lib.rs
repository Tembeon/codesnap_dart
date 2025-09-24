use std::ffi::{c_char, CStr, CString};
use std::ptr;

use codesnap::config::SnapshotConfig;
use codesnap::snapshot::snapshot_data::SnapshotData;

const CODESNAP_OK: i32 = 0;
const CODESNAP_ERR_NULL_ARG: i32 = -1;
const CODESNAP_ERR_INVALID_UTF8: i32 = -2;
const CODESNAP_ERR_CONFIG: i32 = 1;
const CODESNAP_ERR_SNAPSHOT: i32 = 2;

#[repr(C)]
pub struct CodesnapBuffer {
    pub data: *mut u8,
    pub len: usize,
}

#[repr(C)]
pub struct CodesnapResult {
    pub code: i32,
    pub data: CodesnapBuffer,
    pub error: *mut c_char,
}

impl CodesnapResult {
    fn ok(bytes: Vec<u8>) -> Self {
        if bytes.is_empty() {
            return Self {
                code: CODESNAP_OK,
                data: CodesnapBuffer {
                    data: ptr::null_mut(),
                    len: 0,
                },
                error: ptr::null_mut(),
            };
        }

        let mut boxed = bytes.into_boxed_slice();
        let ptr = boxed.as_mut_ptr();
        let len = boxed.len();
        std::mem::forget(boxed);

        Self {
            code: CODESNAP_OK,
            data: CodesnapBuffer { data: ptr, len },
            error: ptr::null_mut(),
        }
    }

    fn err(code: i32, message: impl Into<String>) -> Self {
        let c_string = CString::new(message.into()).unwrap_or_else(|_| {
            CString::new("codesnap_ffi: failed to convert error message to CString").unwrap()
        });

        Self {
            code,
            data: CodesnapBuffer {
                data: ptr::null_mut(),
                len: 0,
            },
            error: c_string.into_raw(),
        }
    }
}

#[no_mangle]
pub unsafe extern "C" fn codesnap_generate_png(config_json: *const c_char) -> CodesnapResult {
    if config_json.is_null() {
        return CodesnapResult::err(CODESNAP_ERR_NULL_ARG, "codesnap_generate_png: config_json is null");
    }

    let config_str = match CStr::from_ptr(config_json).to_str() {
        Ok(str_ref) => str_ref,
        Err(err) => {
            return CodesnapResult::err(
                CODESNAP_ERR_INVALID_UTF8,
                format!("codesnap_generate_png: invalid UTF-8 input: {err}"),
            );
        }
    };

    let png_bytes = match generate_png_bytes(config_str) {
        Ok(bytes) => bytes,
        Err(err) => return err,
    };

    CodesnapResult::ok(png_bytes)
}

fn generate_png_bytes(config_json: &str) -> Result<Vec<u8>, CodesnapResult> {
    let config: SnapshotConfig = serde_json::from_str(config_json).map_err(|err| {
        CodesnapResult::err(
            CODESNAP_ERR_CONFIG,
            format!("codesnap_generate_png: failed to parse config JSON: {err}"),
        )
    })?;

    let snapshot = config.create_snapshot().map_err(|err| {
        CodesnapResult::err(
            CODESNAP_ERR_SNAPSHOT,
            format!("codesnap_generate_png: failed to build snapshot: {err}"),
        )
    })?;

    match snapshot.png_data().map_err(|err| {
        CodesnapResult::err(
            CODESNAP_ERR_SNAPSHOT,
            format!("codesnap_generate_png: failed to export PNG data: {err}"),
        )
    })? {
        SnapshotData::Image { data, .. } => Ok(data),
        SnapshotData::Text(_) => Err(CodesnapResult::err(
            CODESNAP_ERR_SNAPSHOT,
            "codesnap_generate_png: PNG export unexpectedly returned text data",
        )),
    }
}

#[no_mangle]
pub unsafe extern "C" fn codesnap_free_buffer(buffer: CodesnapBuffer) {
    if buffer.data.is_null() || buffer.len == 0 {
        return;
    }

    let slice = std::slice::from_raw_parts_mut(buffer.data, buffer.len);
    let slice_ptr: *mut [u8] = std::ptr::from_mut(slice);
    drop(Box::from_raw(slice_ptr));
}

#[no_mangle]
pub unsafe extern "C" fn codesnap_free_string(ptr: *mut c_char) {
    if ptr.is_null() {
        return;
    }

    drop(CString::from_raw(ptr));
}

#[no_mangle]
pub unsafe extern "C" fn codesnap_free_result(result: CodesnapResult) {
    codesnap_free_buffer(result.data);
    codesnap_free_string(result.error);
}
