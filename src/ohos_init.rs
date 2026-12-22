//! Resolve Node-API against the Node.js or Electron runtime on OHOS.

use std::ffi::{CStr, CString, OsStr, c_char, c_int, c_void};
use std::os::unix::ffi::OsStrExt;
use std::path::Path;
use std::ptr::null_mut;
use std::sync::OnceLock;

const RTLD_LAZY: c_int = 1;
const NODE_API_VERSION: i32 = 8;

#[repr(C)]
struct DlInfo {
  filename: *const c_char,
  base: *mut c_void,
  symbol: *const c_char,
  address: *mut c_void,
}

extern "C" {
  fn dlopen(filename: *const c_char, flags: c_int) -> *mut c_void;
  fn dlclose(handle: *mut c_void) -> c_int;
  fn dladdr(address: *const c_void, info: *mut DlInfo) -> c_int;
  fn __real_dlsym(handle: *mut c_void, symbol: *const c_char) -> *mut c_void;
}

#[derive(Clone, Copy)]
struct NodeRuntime {
  // Retain the dlopen reference while napi-rs holds pointers into this image.
  handle: usize,
  base: usize,
}

static NODE_RUNTIME: OnceLock<Option<NodeRuntime>> = OnceLock::new();

fn is_runtime_library(path: &Path) -> bool {
  path.file_name().is_some_and(|name| {
    let name = name.as_bytes();
    matches!(name, b"libelectron.so" | b"libnode.so") || name.starts_with(b"libnode.so.")
  })
}

fn symbol_info(address: *mut c_void) -> Option<DlInfo> {
  let mut info = DlInfo {
    filename: std::ptr::null(),
    base: null_mut(),
    symbol: std::ptr::null(),
    address: null_mut(),
  };
  if address.is_null() || unsafe { dladdr(address, &mut info) } == 0 || info.filename.is_null() {
    return None;
  }
  Some(info)
}

fn open_runtime(filename: Option<&CStr>) -> Option<NodeRuntime> {
  let filename = filename.map_or(std::ptr::null(), CStr::as_ptr);
  let handle = unsafe { dlopen(filename, RTLD_LAZY) };
  if handle.is_null() {
    return None;
  }

  let node_version = unsafe { __real_dlsym(handle, c"napi_get_node_version".as_ptr()) };
  let create_string = unsafe { __real_dlsym(handle, c"napi_create_string_utf8".as_ptr()) };
  if let Some(info) = symbol_info(node_version) {
    let owner = unsafe { CStr::from_ptr(info.filename) };
    let owner = Path::new(OsStr::from_bytes(owner.to_bytes()));
    let is_main_executable = || {
      std::fs::canonicalize(owner)
        .ok()
        .is_some_and(|owner| std::env::current_exe().is_ok_and(|exe| exe == owner))
    };
    if (is_runtime_library(owner) || is_main_executable())
      && symbol_info(create_string).is_some_and(|symbol| symbol.base == info.base)
    {
      return Some(NodeRuntime {
        handle: handle as usize,
        base: info.base as usize,
      });
    }
  }

  unsafe { dlclose(handle) };
  None
}

fn node_runtime() -> Option<NodeRuntime> {
  *NODE_RUNTIME.get_or_init(|| {
    open_runtime(None).or_else(|| {
      // Electron and embedders can put their Node library in a different
      // loader namespace. Try its already mapped file by absolute path.
      let maps = std::fs::read("/proc/self/maps").ok()?;
      maps.split(|byte| *byte == b'\n').find_map(|line| {
        let path = &line[line.iter().position(|byte| *byte == b'/')?..];
        if !is_runtime_library(Path::new(OsStr::from_bytes(path))) {
          return None;
        }
        open_runtime(Some(&CString::new(path).ok()?))
      })
    })
  })
}

// Node calls this before napi_register_module_v1. A version above the
// supported range makes the loader reject the addon before registration.
#[no_mangle]
extern "C" fn node_api_module_get_api_version_v1() -> i32 {
  if node_runtime().is_some() {
    return NODE_API_VERSION;
  }
  eprintln!("node-screenshots: Node.js or Electron Node-API exports are unavailable");
  i32::MAX - 1
}

// Only dlsym calls made inside this addon (including napi-sys) are wrapped.
#[no_mangle]
unsafe extern "C" fn __wrap_dlsym(handle: *mut c_void, name: *const c_char) -> *mut c_void {
  let bytes = unsafe { CStr::from_ptr(name) }.to_bytes();
  let node_api = bytes.starts_with(b"napi_") || bytes.starts_with(b"node_api_");
  if !node_api && !bytes.starts_with(b"uv_") {
    return unsafe { __real_dlsym(handle, name) };
  }
  let Some(runtime) = node_runtime() else {
    return null_mut();
  };
  let address = unsafe { __real_dlsym(runtime.handle as *mut c_void, name) };
  // Handle lookups can also search dependencies. Never dispatch a Node-API
  // call to a different image, such as the system ArkTS runtime.
  if node_api && !symbol_info(address).is_some_and(|symbol| symbol.base as usize == runtime.base) {
    return null_mut();
  }
  address
}
