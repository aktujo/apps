// SPDX-License-Identifier: MIT
//! The native library of aktujo's apps (kernoid RFC 0011, 4): kernoid's bridge comes along as a dependency – its
//! generated API is the one Dart calls – and aktujo's archive is the program `aktujo` in it, registered when the
//! library loads ([`kernoid_programs`]). Dart calls it with `programCall('aktujo', method, json)`; answers are JSON.

mod archive;

use std::sync::Arc;

pub use kernoid_bridge;

/// Registers aktujo's part – kernoid's `loadKernoid(library: 'aktujo_bridge')` calls it once.
#[unsafe(no_mangle)]
pub extern "C" fn kernoid_programs() {
    kernoid_bridge::program::register("aktujo", Arc::new(archive::Archive::default()));
}
