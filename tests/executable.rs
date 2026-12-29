//! The executable as Arto runs it: started with no arguments, spoken to over
//! standard input and output, and asking a Slite that listens on a local port.

use arto_driver::{Client, ClientError, InitializeResult};
use serde_json::{Value, json};
use std::io::{BufRead, BufReader, Read, Write};
use std::net::TcpListener;
use std::process::{Command, Stdio};
use std::sync::{Arc, Mutex};

struct Slite {
    url: String,
    keys: Arc<Mutex<Vec<String>>>,
}

fn slite(status: &'static str) -> Slite {
    let listener = TcpListener::bind("127.0.0.1:0").unwrap();
    let url = format!("http://{}", listener.local_addr().unwrap());
    let keys = Arc::new(Mutex::new(Vec::new()));
    let seen = keys.clone();
    std::thread::spawn(move || {
        for stream in listener.incoming() {
            let mut stream = stream.unwrap();
            for line in BufReader::new(stream.try_clone().unwrap()).lines() {
                let line = line.unwrap();
                if line.is_empty() {
                    break;
                }
                if let Some((name, value)) = line.split_once(':')
                    && name.eq_ignore_ascii_case("x-slite-api-key")
                {
                    seen.lock().unwrap().push(value.trim().to_string());
                }
            }
            let body = r#"{"organizationName":"Acme"}"#;
            let _ = write!(
                stream,
                "HTTP/1.1 {status}\r\nContent-Type: application/json\r\n\
                 Content-Length: {}\r\nConnection: close\r\n\r\n{body}",
                body.len()
            );
        }
    });
    Slite { url, keys }
}

struct Session {
    answer: Result<InitializeResult, ClientError>,
    log: String,
}

fn initialize(settings: Value, environment: Option<&str>) -> Session {
    let mut command = Command::new(env!("CARGO_BIN_EXE_arto-driver-slite"));
    command
        .env_remove("SLITE_API_KEY")
        .env("RUST_LOG", "trace")
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::piped());
    if let Some(key) = environment {
        command.env("SLITE_API_KEY", key);
    }
    let mut driver = command.spawn().unwrap();
    let client = Client::connect(
        BufReader::new(driver.stdout.take().unwrap()),
        driver.stdin.take().unwrap(),
        |_| {},
    );
    let answer = client.initialize(settings);
    client.exit();
    let mut log = String::new();
    driver
        .stderr
        .take()
        .unwrap()
        .read_to_string(&mut log)
        .unwrap();
    assert!(driver.wait().unwrap().success(), "{log}");
    Session { answer, log }
}

fn prints(text: &str) -> Value {
    if cfg!(windows) {
        json!(["cmd", "/c", "echo", text])
    } else {
        json!(["echo", text])
    }
}

#[test]
fn slite_is_asked_with_the_key_that_comes_first() {
    for (mut settings, expected) in [
        (
            json!({"apiKeyCommand": prints("from-command"), "apiKey": "from-setting"}),
            "from-command",
        ),
        (json!({"apiKey": "from-setting"}), "from-setting"),
        (json!({}), "from-environment"),
    ] {
        let slite = slite("200 OK");
        settings["apiUrl"] = json!(slite.url);
        settings["pollSeconds"] = json!(0);

        let session = initialize(settings, Some("from-environment"));

        assert_eq!(session.answer.unwrap().root.title, "Acme");
        assert_eq!(*slite.keys.lock().unwrap(), [expected]);
        assert!(!session.log.contains(expected), "{}", session.log);
    }
}

#[test]
fn a_refused_key_asks_the_reader_to_sign_in_without_repeating_it() {
    let slite = slite("401 Unauthorized");

    let session = initialize(json!({"apiKey": "sk-secret", "apiUrl": slite.url}), None);

    let error = session.answer.unwrap_err();
    assert!(error.is_sign_in_required(), "{error:?}");
    assert!(!format!("{error:?}").contains("sk-secret"), "{error:?}");
    assert!(!session.log.contains("sk-secret"), "{}", session.log);
}
