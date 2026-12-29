# Release the Slite driver apart from Arto

Status: Accepted

## Context

Arto carried the Slite driver inside the app, so every reader had it, whether
or not they use Slite, and a fix to it waited for a release of Arto.

## Decision

The Slite driver lives in a repository of its own and reaches a reader only
when they add it to Arto as an extension.

## Alternatives considered

- Keep it in Arto and hide it until it is turned on. Every reader would still
  carry it, and it would still be released with Arto.
- Keep the source in Arto's repository and release it separately. Arto finds
  an extension by the latest release of its repository, which there is Arto's
  own.

## Consequences

- A fix to the driver reaches readers without a release of Arto, and the other
  way round.
- What the two have to agree on is the driver protocol and the extension
  manifest, which neither can change alone.
- A reader has to add the extension before the first Slite workspace opens.
