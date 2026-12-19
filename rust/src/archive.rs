// SPDX-License-Identifier: MIT
//! The archive on the device as kernoid's program `aktujo`: methods named by text, input and answer in JSON. Only
//! translation – what the archive does is the SDK's.

use std::path::PathBuf;
use std::sync::Mutex;

use aktujo_sdk::{KeyError, KeyStore, Workspace};
use kernoid_bridge::api::kernoid::Kernoid;
use kernoid_bridge::program::{Program, Reply};
use serde::{Deserialize, Serialize};
use serde_json::{Value, json};

/// The archive of this app: the data folder once Dart opened it.
#[derive(Default)]
pub struct Archive {
    workspace: Mutex<Option<Workspace>>,
}

impl std::fmt::Debug for Archive {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.write_str("Archive")
    }
}

/// The key of one data folder: the one handed over, or the one made for a new folder.
struct HandedKey(Mutex<Option<[u8; 32]>>);

impl KeyStore for HandedKey {
    fn get(&self, _name: &str) -> Result<Option<[u8; 32]>, KeyError> {
        Ok(*self.0.lock().unwrap_or_else(|e| e.into_inner()))
    }

    fn set(&self, _name: &str, secret: &[u8; 32]) -> Result<(), KeyError> {
        *self.0.lock().unwrap_or_else(|e| e.into_inner()) = Some(*secret);
        Ok(())
    }
}

fn hex(bytes: &[u8]) -> String {
    bytes.iter().map(|b| format!("{b:02x}")).collect()
}

fn unhex(text: &str) -> Option<[u8; 32]> {
    let text = text.trim();
    if text.len() != 64 {
        return None;
    }
    let mut key = [0u8; 32];
    for (i, byte) in key.iter_mut().enumerate() {
        *byte = u8::from_str_radix(text.get(2 * i..2 * i + 2)?, 16).ok()?;
    }
    Some(key)
}

#[derive(Deserialize)]
struct Opening {
    folder: PathBuf,
    /// The key Dart keeps, in hex; none for a new folder.
    key: Option<String>,
}

#[derive(Deserialize)]
struct Naming {
    name: String,
}

#[derive(Serialize)]
struct SpaceItem {
    id: String,
    name: Option<String>,
    documents: usize,
    trashed: usize,
    relay: Option<String>,
}

impl Archive {
    fn answer(&self, method: &str, input: &[u8]) -> Result<Value, String> {
        let mut slot = self.workspace.lock().unwrap_or_else(|e| e.into_inner());
        if method == "open" {
            let opening: Opening = serde_json::from_slice(input).map_err(|e| e.to_string())?;
            let handed = match &opening.key {
                Some(text) => Some(unhex(text).ok_or("the key is not 64 hex digits")?),
                None => None,
            };
            let keys = HandedKey(Mutex::new(handed));
            let workspace = Workspace::open(&opening.folder, &keys).map_err(|e| e.to_string())?;
            let key = keys.0.lock().unwrap_or_else(|e| e.into_inner()).map(|k| hex(&k));
            *slot = Some(workspace);
            return Ok(json!({ "key": key }));
        }
        let workspace = slot.as_mut().ok_or("the archive is not open")?;
        match method {
            "spaces" => {
                let spaces: Vec<SpaceItem> = workspace
                    .spaces()
                    .map_err(|e| e.to_string())?
                    .into_iter()
                    .map(|s| SpaceItem {
                        id: s.id.to_string(),
                        name: s.name,
                        documents: s.documents,
                        trashed: s.trashed,
                        relay: s.relay,
                    })
                    .collect();
                Ok(json!(spaces))
            }
            "found_space" => {
                let naming: Naming = serde_json::from_slice(input).map_err(|e| e.to_string())?;
                let space = workspace.found_space(&naming.name).map_err(|e| e.to_string())?;
                Ok(json!({ "id": space.to_string() }))
            }
            _ => Err(format!("aktujo has no method {method}")),
        }
    }
}

impl Program for Archive {
    fn call<'a>(&'a self, _account: Option<&'a Kernoid>, method: &'a str, input: Vec<u8>) -> Reply<'a> {
        Box::pin(async move {
            let value = self.answer(method, &input)?;
            serde_json::to_vec(&value).map_err(|e| e.to_string())
        })
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[tokio::test]
    async fn the_archive_answers_through_kernoids_program_call() {
        crate::kernoid_programs();
        let folder = std::env::temp_dir().join(format!("aktujo-bridge-test-{}", std::process::id()));
        let call = |method: &'static str, input: Value| {
            kernoid_bridge::api::program::program_call("aktujo".into(), method.into(), input.to_string().into_bytes())
        };
        let refused = call("spaces", json!({})).await.unwrap_err();
        assert_eq!(refused.message, "the archive is not open");
        let opened: Value = serde_json::from_slice(&call("open", json!({ "folder": folder })).await.unwrap()).unwrap();
        assert_eq!(opened["key"].as_str().unwrap().len(), 64, "a new folder makes a key for Dart to keep");
        call("found_space", json!({ "name": "Home" })).await.unwrap();
        let spaces: Value = serde_json::from_slice(&call("spaces", json!({})).await.unwrap()).unwrap();
        assert_eq!(spaces[0]["name"], "Home");
        let _ = std::fs::remove_dir_all(folder);
    }
}
