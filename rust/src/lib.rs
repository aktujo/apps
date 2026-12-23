// SPDX-License-Identifier: MIT
//! The native library of aktujo's app (KPR 0008, 21): kernoid's bridge comes along as a dependency – its generated API is
//! the one Dart calls – and aktujo's archive is the program `aktujo` in it, registered when the library loads
//! ([`kernoid_programs`]).

mod archive;
mod program;

use std::sync::Arc;

pub use kernoid_bridge;

/// Registers aktujo's part – `loadKernoid(library: 'aktujo_bridge')` calls it once.
#[unsafe(no_mangle)]
pub extern "C" fn kernoid_programs() {
    kernoid_bridge::program::register("aktujo", Arc::new(program::AktujoProgram::default()));
}
