# Run `nix develop` (or use direnv) first so every tool is on PATH.

set shell := ["bash", "-euo", "pipefail", "-c"]

# List the recipes.
default:
    @just --list

# Format every source.
fmt:
    cargo fmt --all
    nix fmt flake.nix

# Check formatting without changing files.
fmt-check:
    cargo fmt --all --check

# Lint with every warning as an error.
lint:
    cargo clippy --locked --workspace --all-targets -- -D warnings
    cargo clippy --locked --test executable -- -D warnings

# Run the tests that stay inside their own process.
test:
    cargo test --locked --workspace

# Run the executable against a Slite that listens on a local port. Apart from
# `test`, so that a machine whose ports are not to be touched can leave it out.
e2e:
    cargo test --locked --test executable

# Stamp a copy of the manifests the way a release does, so a placeholder the
# release workflow would no longer find fails here, on every OS.
stamp-check:
    tmp=$(mktemp -d) && cp Cargo.toml Cargo.lock "$tmp" && perl scripts/stamp-version.pl 0.0.0-ci "$tmp"

# Check the workflow files.
workflows:
    actionlint
    zizmor --offline --min-severity low .github

# Build the executable for a target and put it in dist/ under its asset name.
[script("bash")]
dist target:
    set -euo pipefail
    cargo build --release --locked --target "{{ target }}" -p arto-driver-slite
    suffix=""
    case "{{ target }}" in *-windows-*) suffix=".exe" ;; esac
    mkdir -p dist
    cp "target/{{ target }}/release/arto-driver-slite$suffix" "dist/arto-driver-slite-{{ target }}$suffix"

# Write dist/arto-extension.json from the five executables in dist/.
manifest version:
    cargo run --locked -p xtask -- manifest "{{ version }}" dist

# Everything CI runs, but for `e2e` and `workflows`, which it runs beside this.
ci: fmt-check lint test stamp-check
