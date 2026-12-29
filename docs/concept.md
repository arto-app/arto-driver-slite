# Concept

This document describes what arto-driver-slite is for and the ideas every
design decision rests on. It is rewritten in place as the concept evolves;
decisions built on it are recorded as ADRs.

## What it is

An extension of [Arto](https://github.com/arto-app/Arto), the Markdown reader,
that brings a [Slite](https://slite.com) workspace into it. Arto starts it as a
process of its own and speaks Arto's driver protocol with it.

## Who it is for

Readers of Arto whose team writes in Slite. Everybody else never sees it: Arto
knows nothing of Slite until this extension is added.

## Principles

- **Read only.** Nothing in the workspace is ever changed.
- **The key stays secret.** The API key goes to Slite and nowhere else: not
  into a log, an error, an argument or a file.
- **A note reads as Slite shows it.** Its order, its links and what Slite
  knows about it come through; what cannot be shown is left out rather than
  guessed.
- **Arto owns the reading.** The driver hands over Markdown and leaves how it
  looks to Arto.

## What it does not do

- Write, comment, or change a review state.
- Keep a copy of the workspace for reading offline.
- Run by hand as a command-line client of Slite.
