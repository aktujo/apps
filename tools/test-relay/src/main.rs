// SPDX-License-Identifier: MIT
//! Runs kernoid's relay in memory on a port of this machine – the one given, or a free one –, prints the address spaces
//! are synchronised through, and stops when it is stopped. For tests only: anyone who reaches it founds spaces.

use std::sync::Arc;

use axum::http::{Extensions, HeaderMap};
use kernoid_db::{Db, sqlite::SqliteDb};
use kernoid_relay::{BoxFuture, Founder, Founders, Relay};

/// The name aktujo's spaces have at a relay.
const SCHEME: &str = "aktujo";

#[derive(Debug)]
struct WithoutAccounts;

impl Founders for WithoutAccounts {
    fn founder<'a>(&'a self, _: &'a Extensions, _: &'a HeaderMap) -> BoxFuture<'a, Option<Founder>> {
        Box::pin(std::future::ready(None))
    }
}

#[tokio::main]
async fn main() -> Result<(), Box<dyn std::error::Error>> {
    let port: u16 = std::env::args().nth(1).map_or(Ok(0), |port| port.parse())?;
    let db = Db::from(SqliteDb::in_memory().await?);
    kernoid_relay::migrate(&db).await?;
    let relay = Relay::alone(db, &[SCHEME.to_owned()], Some(uuid::Uuid::nil()), Arc::new(WithoutAccounts));
    let listener = tokio::net::TcpListener::bind(("127.0.0.1", port)).await?;
    println!("http://{}/relay/{SCHEME}", listener.local_addr()?);
    axum::serve(listener, kernoid_relay::router(relay)).await?;
    Ok(())
}
