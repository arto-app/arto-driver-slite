# What a release holds

Arto installs the driver from the latest release of this repository that is not
a pre-release. That release holds the executable for each supported system,
uncompressed, and `arto-extension.json`, which names them.

| System | Executable |
| --- | --- |
| macOS on Apple silicon | `arto-driver-slite-aarch64-apple-darwin` |
| Linux on x86-64 | `arto-driver-slite-x86_64-unknown-linux-gnu` |
| Linux on arm64 | `arto-driver-slite-aarch64-unknown-linux-gnu` |
| Windows on x86-64 | `arto-driver-slite-x86_64-pc-windows-msvc.exe` |
| Windows on arm64 | `arto-driver-slite-aarch64-pc-windows-msvc.exe` |

Arto starts the executable without arguments and speaks its
[driver protocol](https://github.com/arto-app/Arto/blob/main/docs/spec/drivers.md)
over standard input and output.

## `arto-extension.json`

The format is Arto's. This is what the driver writes in it:

```json
{
  "manifestVersion": 1,
  "id": "slite",
  "name": "Slite",
  "version": "0.1.0",
  "description": "Read a Slite workspace in Arto",
  "protocolVersion": 1,
  "secret": {
    "setting": "apiKey",
    "label": { "en": "API key", "ja": "API キー" },
    "hint": {
      "en": "Create a key in Slite under Settings > API.",
      "ja": "Slite の Settings > API でキーを作成してください。"
    }
  },
  "executables": {
    "aarch64-apple-darwin": {
      "asset": "arto-driver-slite-aarch64-apple-darwin",
      "sha256": "<hex>"
    }
  }
}
```

- `secret` asks the reader for the API key. Arto passes it as
  `settings.apiKey` in `initialize`.
- `executables` has an entry for every system in the table above.
- `sha256` tells a damaged download from a whole one. It does not say who made
  the file: whoever can replace the executable can replace the manifest too.

The macOS executable is signed ad hoc, which Apple silicon requires to run it
at all. It is not notarized.
