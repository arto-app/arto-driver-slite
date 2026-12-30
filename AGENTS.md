# arto-driver-slite

An [Arto](https://github.com/arto-app/Arto) extension that reads a
[Slite](https://slite.com) workspace.

## How it is built

- **Test first.** Red → green → refactor. Write the failing test before the
  code that makes it pass.
- **Each layer holds one thing.** Put a fact in the one layer that owns it,
  and nowhere else.

  | Layer | Holds |
  | --- | --- |
  | `docs/concept.md` | what this is and for whom |
  | `docs/adr/` | one decision and why it was made |
  | `docs/spec/` | the behaviour users and other components can rely on |
  | Tests | the details that pin the behaviour down: rules, boundaries, tables |
  | Code | how it is done |
  | Commits | why a change was made |
  | Comments | why it is not done another way |

  Before writing, fixing or reviewing a record, read `docs/adr/README.md`;
  before writing, fixing or reviewing a spec, read `docs/spec/README.md`.
  Follow their writing order.
- **Dependencies are current.** Before adding or bumping one, look up its
  latest release in the registry. Do not copy a version from memory or from
  another repository.

## Quality gate

Run `just ci` before reporting a change as done. CI runs the same recipe, and
beside it `just e2e` and `just workflows`. `just e2e` opens a local port.

The API key never reaches a log, an error, an argument or a file. A change that
touches settings, requests or errors keeps the tests that check it. Test data
is made up: nothing from a real workspace goes into this repository.

## What Arto relies on

Arto reads `arto-extension.json` and the names of the files beside it, starts
the executable without arguments, passes the key as `settings.apiKey`, and
styles the classes `source-children` and `source-child-link`. A change to any
of these needs the matching change in
[arto-app/Arto](https://github.com/arto-app/Arto).

`arto-driver` comes from Arto's repository at a release tag. Moving the tag may
move the protocol version the manifest declares, which older versions of Arto
do not speak.

## Layout

| Path | What lives there |
| --- | --- |
| `src/` | the driver: Slite's API, the tree, notes as Markdown |
| `tests/workspace.rs` | the driver asked through Arto's client, over a workspace kept in memory |
| `tests/options.rs` | what the executable answers to `--version` and `--help` |
| `tests/executable.rs` | the executable against a fake Slite on a local port (`just e2e`) |
| `xtask/` | writes `arto-extension.json` for a release |
| `scripts/` | what the release workflow and `just ci` both run |
| `docs/` | concept, ADRs, specs |

## Language

- README, docs and commit messages: English
- Code comments, log and error messages: English

## Commits

Scoped Commits:

```
<scope>: <description>

<why this change is needed>
```

- The scope names where the change is, from the table below. Several scopes
  are joined with `, `; a change across the whole tree uses `treewide`.
- The description starts in lower case, has no trailing period, and stays
  within 72 characters.
- The body explains why. The code shows how; the tests show what.
- A release commit is `release: vX.Y.Z`.
- A breaking change says so in the body and carries a `BREAKING CHANGE:`
  trailer.

| Scope | Covers |
| --- | --- |
| `driver` | `src/`, `tests/` |
| `xtask` | `xtask/` |
| `docs` | `README.md`, `docs/concept.md` |
| `adr` | `docs/adr/` |
| `spec` | `docs/spec/` |
| `agents` | `AGENTS.md`, `.claude/` |
| `build` | `justfile`, `Cargo.toml`, `rust-toolchain.toml`, `.cargo/`, `scripts/` |
| `ci` | `.github/` |
| `nix` | `flake.nix`, `flake.lock` |
| `deps` | dependency updates |

Add a row when a new area appears.
