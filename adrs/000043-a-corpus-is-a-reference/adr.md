# ADR.43: A corpus verb hands its caller a corpus, which is a reference, or a document, and each read of a corpus has a verb

- Status: approved
- Date: 2026-11-29
- Merge request: https://gitlab.creature-workshop.com/ksoft/strata/-/merge_requests/121
- Argued from: https://gitlab.creature-workshop.com/ksoft/strata/-/merge_requests/120
- Implementation: STRATA-263

## Context

[ADR.42@strata](../000042-live-and-current/adr.md) makes what a verb hands
its caller an abstract value, which the caller reads and changes through
verbs. It does not name the values, or say which verbs a caller can count
on.

It also leaves a trap. A variable holds a copy. If each value held its own
copy of the header, a write through one value would leave every other copy
out of date, and a later write through one of those would give two
documents the same number
([ADR.10@strata](../000010-the-toc/adr.md)).

## Decision

- A corpus verb hands its caller one of two values: a **corpus** or a
  **document**.
- A corpus is a reference. It says which corpus is meant, and it holds no
  copy of the header.
- The header has one place, at rest. A verb that needs the header MUST
  read it there each time it is called.

  ```
  the value a caller holds     ->  runs/
  a verb that needs the header ->  runs/__header__.strh, read on each call
  ```

- A document is handed to its caller as a SILT document
  ([ADR.32@strata](../000032-silt/adr.md)). SILT's verbs read and change
  it as they do any SILT document
  ([ADR.34@strata](../000034-the-at-verbs-are-silts-porcelain/adr.md)).
  This record changes none of them: no SILT verb takes a corpus or reads
  a file of one.
- A verb that reads a document from a corpus, or writes one back, is a
  strata verb. A strata verb is built from SILT's verbs, and a SILT verb
  never calls a strata verb.
- A caller MUST NOT read inside a corpus, build the path of one of its
  files, or open one of its files itself. For each thing a caller needs
  from a corpus, a tool MUST offer a verb: at least the header, the
  documents the header lists, and one document.

## Consequences

A caller cannot hold a header that is out of date, because it holds none.
Every value that refers to one corpus shows the same header, and a write
made through one is seen through all of them.

A corpus stays valid after a write. A caller keeps one value for as long
as it works on the corpus.

The cost is one read of the header for each call that needs it. A copy
kept between two calls would save the read and bring the trap back, so
this record allows none.

A document does not say which corpus it came from. A caller that saves one
names the corpus and the document's path.

How a corpus is written in memory can change without changing a caller.
The layout of a corpus's files can change the same way, because no caller
builds a path into it.
