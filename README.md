# arto-driver-slite

An [Arto](https://github.com/arto-app/Arto) extension that reads a
[Slite](https://slite.com) workspace.

The workspace's channels and notes appear as a tree in Arto's panel, a note
opens as Markdown with its links leading to other notes, a collection reads as
a table, and the palette searches the whole workspace. It only reads: nothing
in Slite is ever changed.

## Install

> [!NOTE]
> The version of Arto that can add extensions is not released yet, and neither
> is the first version of this one. Until then, Arto includes its own
> Slite driver and needs nothing from here.

1. In Slite, create a key under Settings > API.
2. In Arto's preferences, add the extension `arto-app/arto-driver-slite`.
3. Add a Slite connection and save the key. Arto keeps it in the system's
   credential store.

Arto fetches the executable for macOS (Apple silicon), Linux or Windows (x86-64
and arm64) from this repository's latest release.

To keep the key elsewhere, such as in a password manager, name a command that
prints it in Arto's `config.json`:

```json
{
  "mounts": [
    {
      "id": "acme",
      "label": "Acme Slite",
      "driver": "slite",
      "settings": { "apiKeyCommand": ["op", "read", "op://Private/Slite/key"] }
    }
  ]
}
```

[docs/spec/slite.md](docs/spec/slite.md) describes every setting and what is
shown.

## Development

Enter the development shell with `nix develop` (or copy `.envrc.sample` to
`.envrc` and `direnv allow`), then:

```sh
just fmt   # format every source
just ci    # format check, lint, tests
just e2e   # run the executable against a fake Slite on a local port
```

The design lives in [docs/concept.md](docs/concept.md), the decisions behind it
in [docs/adr/](docs/adr/), and the behaviour it promises in
[docs/spec/](docs/spec/).

### Releasing

Publish a GitHub Release for a new tag `vX.Y.Z` **as a pre-release**. The
release workflow builds the five executables, writes `arto-extension.json`,
attaches them all, and then makes the release the latest, which is when Arto
starts to offer it.

## License

MIT. See [LICENSE](LICENSE).
