# Reading Slite

What a reader sees of a Slite workspace in Arto. The driver only reads; it
never writes to the workspace.

## Adding a workspace

Adding extensions from Arto's preferences is **not in a released version of
Arto yet**. In the version that brings it, enter `arto-app/arto-driver-slite`
where Preferences asks for an extension, then add a Slite connection and save
an API key made under Settings > API in Slite. Arto keeps the key in the
system's credential store.

The connection can also be written in Arto's `config.json`:

```json
{
  "mounts": [
    {
      "id": "acme",
      "label": "Acme Slite",
      "driver": "slite",
      "settings": {
        "apiKeyCommand": ["security", "find-generic-password", "-s", "slite", "-w"]
      }
    }
  ]
}
```

## Settings

| Setting | Meaning |
| --- | --- |
| `apiKeyCommand` | A program and its arguments that print the API key, such as one reading it from the macOS keychain as above |
| `apiKey` | The API key. Arto adds the one saved in its preferences here; do not write a key into `config.json`, which is a plain file |
| `pollSeconds` | How often to ask Slite what changed. A minute unless set; `0` never asks |
| `apiUrl` | Where Slite's API is, if not `https://api.slite.com/v1` |

The key is taken from `apiKeyCommand`, then `apiKey`, then the environment
variable `SLITE_API_KEY`. An `apiKeyCommand` that fails or prints nothing is an
error; the others are not tried in its place.

The driver never writes the key to its log or into an error. When
`apiKeyCommand` fails, what it printed to standard error is shown, so a command
should not print the key there.

A missing key, or one Slite refuses, shows in Arto as a request to sign in,
with what to do.

## What is shown

The workspace's channels are the top of the tree, with their notes under them
and nested notes under those. A note with notes under it is both read and
opened.

A note reads as its Markdown. What Slite knows about it beyond its text — its
creation and update times, review state and review owner, its address in Slite,
and the columns of a collection's row — heads it as a table. Review owners are
named when their profiles can be read; their IDs remain available when a
profile cannot be read. A link to another note of the same workspace opens that
note in Arto; a link to another workspace opens in the browser.

A collection reads as a table of its records and their column values, with each
record linked to its document. Ordinary pages show their child documents as
compact links after the body, including pages with no body text. Both use the
same child order as the sidebar.

Searching from Arto's palette searches the whole workspace, through Slite's own
search.

An edit made in Slite reaches Arto at the next time the driver asks, which can
be a few minutes later: Slite's search, which the driver asks, takes a while to
see an edit. A note deleted in Slite stays in the tree until the connection is
reloaded.

## What is not shown

- The document's creator or last editor: Slite's public API does not return
  them.
- Notes shared with the reader alone, whose channel the reader cannot see.
- Images that are not addressed by a full URL.
