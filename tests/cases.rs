//! The crate must hand out what the repository holds, no more and no less.
//!
//! The cases are files; the crate's list of them is generated. These tests
//! compare the two, so a file the generator skipped, or a case it invented,
//! is caught here and not by a reader that quietly graded itself against
//! fewer cases than exist.

use std::collections::BTreeSet;
use std::path::Path;

use athenaeum::Expectation;
use athenaeum::manifest::CASES;

fn names_in(directory: &str) -> BTreeSet<String> {
    let directory = Path::new(env!("CARGO_MANIFEST_DIR")).join(directory);
    std::fs::read_dir(&directory)
        .unwrap_or_else(|error| panic!("{} should be readable: {error}", directory.display()))
        .map(|entry| entry.expect("a directory entry").path())
        .filter(|path| {
            path.extension()
                .is_some_and(|extension| extension == "toml")
        })
        .map(|path| {
            path.file_stem()
                .expect("a case file to have a name")
                .to_string_lossy()
                .into_owned()
        })
        .collect()
}

fn names_expecting(accepted: bool) -> BTreeSet<String> {
    CASES
        .iter()
        .filter(|case| matches!(case.expectation, Expectation::Accepted) == accepted)
        .map(|case| case.name.to_owned())
        .collect()
}

#[test]
fn every_valid_case_file_is_exposed_as_accepted() {
    let mut on_disk = names_in("manifest/cases/valid");
    on_disk.insert("example".to_owned());

    assert_eq!(names_expecting(true), on_disk);
}

#[test]
fn every_invalid_case_file_is_exposed_as_rejected() {
    assert_eq!(names_expecting(false), names_in("manifest/cases/invalid"));
}

#[test]
fn a_case_carries_the_text_of_its_file() {
    let case = CASES
        .iter()
        .find(|case| case.name == "zero-timeout")
        .expect("the zero-timeout case to be exposed");
    let on_disk = std::fs::read_to_string(
        Path::new(env!("CARGO_MANIFEST_DIR")).join("manifest/cases/invalid/zero-timeout.toml"),
    )
    .expect("the case file to be readable");

    assert_eq!(case.toml, on_disk);
}

#[test]
fn a_rejected_case_carries_the_violation_its_first_line_states() {
    let case = CASES
        .iter()
        .find(|case| case.name == "zero-timeout")
        .expect("the zero-timeout case to be exposed");

    assert_eq!(
        case.expectation,
        Expectation::Rejected {
            path: "$.gates.regression.timeout_seconds",
            keyword: "minimum",
        }
    );
}

#[test]
fn the_schema_and_the_example_are_the_files_in_the_repository() {
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));

    assert_eq!(
        athenaeum::manifest::SCHEMA,
        std::fs::read_to_string(root.join("manifest/schema.json")).expect("the schema")
    );
    assert_eq!(
        athenaeum::manifest::EXAMPLE,
        std::fs::read_to_string(root.join("manifest/example.toml")).expect("the example")
    );
}

#[test]
fn the_worker_image_cases_are_exposed_with_the_rule_each_breaks() {
    let rejected = |name: &str| {
        CASES
            .iter()
            .find(|case| case.name == name)
            .unwrap_or_else(|| panic!("the {name} case to be exposed"))
            .expectation
    };

    for (name, path, keyword) in [
        ("worker-image-bare-name", "$.worker.image", "pattern"),
        ("worker-image-no-registry-host", "$.worker.image", "pattern"),
        ("worker-image-empty", "$.worker.image", "pattern"),
        ("worker-image-with-whitespace", "$.worker.image", "pattern"),
        (
            "worker-image-without-tag-or-digest",
            "$.worker.image",
            "pattern",
        ),
        ("worker-image-not-a-string", "$.worker.image", "type"),
        ("worker-image-outside-table", "$", "additionalProperties"),
        ("worker-without-image", "$.worker", "required"),
        ("worker-unknown-key", "$.worker", "additionalProperties"),
    ] {
        assert_eq!(
            rejected(name),
            Expectation::Rejected { path, keyword },
            "{name}"
        );
    }

    for name in [
        "worker-image-tag",
        "worker-image-digest",
        "worker-image-registry-port",
        "no-worker",
    ] {
        assert_eq!(rejected(name), Expectation::Accepted, "{name}");
    }
}

#[test]
fn the_schema_names_the_worker_table_and_its_one_field() {
    assert!(athenaeum::manifest::SCHEMA.contains("\"worker\""));
    assert!(athenaeum::manifest::EXAMPLE.contains("[worker]"));
    assert!(athenaeum::manifest::EXAMPLE.contains("image = \""));
}
