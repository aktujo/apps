// SPDX-License-Identifier: MIT
//! aktujo's part of the native library as kernoid's program `aktujo` (KPR 0008, 21): Dart names a method and gives its
//! arguments as JSON; the answer is JSON too – or, for pictures and originals, the bytes themselves.

use std::sync::{Arc, Mutex};

use kernoid_bridge::api::kernoid::Kernoid;
use kernoid_bridge::program::{Program, Reply};
use serde::Deserialize;
use serde::de::DeserializeOwned;
use serde_json::json;

use crate::archive::{self, Archive, ScanOptions};

/// The program: the archive, once Dart opened it, with its folder.
#[derive(Debug, Default)]
pub struct Aktujo {
    archive: Mutex<Option<(String, Arc<Archive>)>>,
}

/// Closes an archive: waits for the calls still running on it, then for its work in the background – after that its
/// folder may be opened again.
fn close(mut archive: Arc<Archive>) {
    loop {
        match Arc::try_unwrap(archive) {
            Ok(last) => return last.close(),
            Err(shared) => archive = shared,
        }
        std::thread::sleep(std::time::Duration::from_millis(5));
    }
}

fn arguments<T: DeserializeOwned>(method: &str, input: &[u8]) -> Result<T, String> {
    serde_json::from_slice(input).map_err(|e| format!("{method}: {e}"))
}

/// The methods whose answers are JSON: each is the method of [`Archive`] by its name, its arguments by theirs.
macro_rules! methods {
    ($archive:expr, $method:expr, $input:expr, { $($name:ident($($argument:ident: $type:ty),*),)* }) => {
        match $method {
            $(stringify!($name) => {
                #[derive(Deserialize)]
                struct Arguments {
                    $($argument: $type,)*
                }
                let Arguments { $($argument),* } = arguments($method, $input)?;
                let answer = $archive.$name($($argument),*)?;
                serde_json::to_vec(&answer).map_err(|e| e.to_string())
            })*
            other => Err(format!("aktujo has no method {other}")),
        }
    };
}

impl Aktujo {
    fn archive(&self) -> Result<Arc<Archive>, String> {
        let slot = self.archive.lock().unwrap_or_else(|e| e.into_inner());
        slot.as_ref().map(|(_, archive)| archive.clone()).ok_or_else(|| "the archive is not open".into())
    }

    /// Opens the data folder and answers with its key, for Dart to keep. An archive that is open stays –
    /// the same folder is never opened twice –; one of another folder is closed first.
    fn open(&self, input: &[u8]) -> Result<Vec<u8>, String> {
        #[derive(Deserialize)]
        struct Opening {
            folder: String,
            /// The key Dart keeps; none for a new folder.
            key: Option<String>,
        }
        let Opening { folder, key } = arguments("open", input)?;
        let mut slot = self.archive.lock().unwrap_or_else(|e| e.into_inner());
        if slot.as_ref().is_none_or(|(open, _)| *open != folder) {
            if let Some((_, archive)) = slot.take() {
                close(archive);
            }
            let archive = Archive::open(folder.clone(), key)?;
            *slot = Some((folder, Arc::new(archive)));
        }
        let key = slot.as_ref().map(|(_, archive)| archive.key());
        serde_json::to_vec(&json!({ "key": key })).map_err(|e| e.to_string())
    }

    fn answer(&self, method: &str, input: &[u8]) -> Result<Vec<u8>, String> {
        match method {
            "open" => return self.open(input),
            "close" => {
                let mut slot = self.archive.lock().unwrap_or_else(|e| e.into_inner());
                if let Some((_, archive)) = slot.take() {
                    close(archive);
                }
                return Ok(b"null".to_vec());
            }
            "scan_preview" => {
                #[derive(Deserialize)]
                struct Preview {
                    path: String,
                    turn: u8,
                    corners: Vec<f32>,
                    options: ScanOptions,
                    width: u32,
                }
                let Preview { path, turn, corners, options, width } = arguments(method, input)?;
                return archive::scan_preview(path, turn, corners, options, width);
            }
            "scan_photo" => {
                #[derive(Deserialize)]
                struct Photo {
                    path: String,
                    width: u32,
                }
                let Photo { path, width } = arguments(method, input)?;
                return archive::scan_photo(path, width);
            }
            "scan_corners" => {
                #[derive(Deserialize)]
                struct Photo {
                    path: String,
                }
                let Photo { path } = arguments(method, input)?;
                let corners = archive::scan_corners(path)?;
                return serde_json::to_vec(&corners).map_err(|e| e.to_string());
            }
            _ => {}
        }
        let archive = self.archive()?;
        match method {
            "set_language" => {
                #[derive(Deserialize)]
                struct Language {
                    language: String,
                }
                let Language { language } = arguments(method, input)?;
                archive.set_language(language);
                return Ok(b"null".to_vec());
            }
            "original" => {
                #[derive(Deserialize)]
                struct Original {
                    space: String,
                    document: String,
                    number: u32,
                }
                let Original { space, document, number } = arguments(method, input)?;
                return archive.original(space, document, number);
            }
            "add_scan" => {
                #[derive(Deserialize)]
                struct Scan {
                    space: String,
                    paths: Vec<String>,
                    title: String,
                    options: ScanOptions,
                }
                let Scan { space, paths, title, options } = arguments(method, input)?;
                let document = archive.add_scan(space, paths, title, options)?;
                return serde_json::to_vec(&document).map_err(|e| e.to_string());
            }
            _ => {}
        }
        methods!(archive, method, input, {
            spaces(),
            found_space(name: String),
            folders(space: String),
            documents(space: String, words: String, folder: Option<String>, bin: bool),
            add_files(space: String, paths: Vec<String>),
            document(space: String, document: String),
            read_again(space: String, document: String),
            set_title(space: String, document: String, title: String),
            file(space: String, document: String, folder: String),
            unfile(space: String, document: String, folder: String),
            rename_folder(space: String, folder: String, name: String),
            remove_folder(space: String, folder: String),
            set_trashed(space: String, document: String, trashed: bool),
            export_file_name(space: String),
            export_space(space: String, path: String),
            import_space(path: String, name: Option<String>),
            device_name(),
            set_device_name(name: String),
            start_sync(space: String, relay: String, founding_key: Option<String>, name: Option<String>),
            sync_now(space: String),
            invite(space: String, another_person: bool, permissions: Vec<String>),
            join(invitation: String, name: Option<String>),
            recover(relay: String, space: String, code: String, name: Option<String>),
            members(space: String),
            remove_member(space: String, member: String, leaving: String, confirmed: Option<String>),
            set_kind(space: String, document: String, kind: Option<String>),
            set_field(space: String, document: String, key: String, text: String),
            confirm_suggestions(space: String, document: String),
            kinds(space: String),
            add_kind(space: String, name: String),
            rename_kind(space: String, kind: String, name: String),
            remove_kind(space: String, kind: String),
            add_field(space: String, kind: String, name: String, field_type: String),
            remove_field(space: String, kind: String, key: String),
            set_word(space: String, kind: String, word: String, weight: u32),
            import_kinds(space: String, path: String),
            sources(),
            add_source(url: String),
            set_source(url: String, active: bool),
            remove_source(url: String),
            catalog(space: String),
            take_template(space: String, source: String, id: String, take: bool),
        })
    }
}

/// The program as kernoid's bridge calls it: the archive waits for the disk and for relays, so every call runs on a
/// thread where it may.
#[derive(Debug, Default)]
pub struct AktujoProgram(Arc<Aktujo>);

impl Program for AktujoProgram {
    fn call<'a>(&'a self, _account: Option<&'a Kernoid>, method: &'a str, input: Vec<u8>) -> Reply<'a> {
        let (aktujo, method) = (self.0.clone(), method.to_owned());
        Box::pin(async move {
            let work = tokio::task::spawn_blocking(move || aktujo.answer(&method, &input));
            work.await.map_err(|e| e.to_string())?
        })
    }
}

#[cfg(test)]
mod tests {
    use serde_json::{Value, json};

    async fn call(method: &str, input: Value) -> Result<Vec<u8>, String> {
        let input = input.to_string().into_bytes();
        let answer = kernoid_bridge::api::program::program_call("aktujo".into(), method.into(), input).await;
        answer.map_err(|e| e.message)
    }

    #[tokio::test]
    async fn the_archive_answers_through_kernoids_program_call() {
        crate::kernoid_programs();
        let folder = std::env::temp_dir().join(format!("aktujo-bridge-program-{}", std::process::id()));
        let _ = std::fs::remove_dir_all(&folder);
        std::fs::create_dir_all(&folder).unwrap();
        let read = |bytes: Vec<u8>| serde_json::from_slice::<Value>(&bytes).unwrap();

        assert_eq!(call("spaces", json!({})).await.unwrap_err(), "the archive is not open");
        let opened = read(call("open", json!({ "folder": folder.join("data"), "key": null })).await.unwrap());
        assert_eq!(opened["key"].as_str().unwrap().len(), 64, "a new folder makes a key for Dart to keep");
        assert_eq!(read(call("set_language", json!({ "language": "de" })).await.unwrap()), Value::Null);
        let space = read(call("found_space", json!({ "name": "Home" })).await.unwrap());
        assert_eq!(read(call("spaces", json!({})).await.unwrap())[0]["name"], "Home");

        let file = folder.join("Lease.pdf");
        std::fs::write(&file, b"%PDF-1.4 lease").unwrap();
        assert_eq!(read(call("add_files", json!({ "space": space, "paths": [file] })).await.unwrap()), 1);
        // What may be left out may be left out: no folder.
        let found = call("documents", json!({ "space": space, "words": "", "bin": false })).await.unwrap();
        let document = read(found)[0]["id"].clone();
        let bytes = call("original", json!({ "space": space, "document": document, "number": 1 })).await.unwrap();
        assert_eq!(bytes, b"%PDF-1.4 lease", "an original comes as its bytes, not as JSON");

        let missing = call("documents", json!({ "space": space })).await.unwrap_err();
        assert!(missing.starts_with("documents: missing field"), "{missing}");
        assert_eq!(call("dance", json!({})).await.unwrap_err(), "aktujo has no method dance");

        // The same folder again: the archive that is open. Another one: that one, with a key of its own; and back with
        // the key that was kept.
        let kept = opened["key"].clone();
        let again = call("open", json!({ "folder": folder.join("data"), "key": kept })).await.unwrap();
        assert_eq!(read(again)["key"], kept);
        let other = read(call("open", json!({ "folder": folder.join("other"), "key": null })).await.unwrap());
        assert_ne!(other["key"], kept);
        assert_eq!(read(call("spaces", json!({})).await.unwrap()), json!([]));
        assert_eq!(read(call("close", json!({})).await.unwrap()), Value::Null);
        assert_eq!(call("spaces", json!({})).await.unwrap_err(), "the archive is not open");
        call("open", json!({ "folder": folder.join("data"), "key": kept })).await.unwrap();
        assert_eq!(read(call("spaces", json!({})).await.unwrap())[0]["name"], "Home");
        call("close", json!({})).await.unwrap();
        let _ = std::fs::remove_dir_all(&folder);
    }
}
