# ADR.40: Unpacked, a corpus's header is the file `__header__.strh` at the corpus's root

- Status: approved
- Date: 2026-11-27
- Merge request: https://gitlab.creature-workshop.com/ksoft/strata/-/merge_requests/115
- Argued from: https://gitlab.creature-workshop.com/ksoft/strata/-/merge_requests/111
- Implementation: STRATA-263

## Context

[ADR.16@strata](../000016-two-document-forms-one-corpus-form/adr.md) lays an
unpacked corpus out as a directory: the header in a file ending
`.strh.head`, and each document at its toc path with a document ending.
[ADR.5@strata](../000005-the-header/adr.md) and
[ADR.31@strata](../000031-strata/adr.md) give the same ending.

None of them says what the file is called before the ending. Two writers
can name it differently, and a reader has to search the directory for it.
The ending is also one that no editor and no tool knows, although the
header is `.strh` text like any document in that form.

## Decision

- Unpacked, a corpus's header is the file `__header__.strh` in the corpus's
  root directory.

  ```
  <root>/__header__.strh       the header
  <root>/jobs/2026-09.strh     the document at the toc path jobs/2026-09
  ```

- No document has the toc path `__header__`, and a writer MUST refuse it. A
  path with `__header__` below a directory, such as `jobs/__header__`, is an
  ordinary path.
- A reader opens the header by that name and MUST NOT look for it under
  another.
- This withdraws the ending `.strh.head` of ADR.5, ADR.16 and ADR.31, and
  nothing else in those records.

## Consequences

A reader opens one known path, so finding a corpus's header needs no
search and no rule for two candidates.

An editor or a tool that knows `.strh` reads the header as what it is.

One toc path is reserved. The name has two underscores on each side so that
a document is unlikely to want it, and a writer that is given it refuses
and says why.

A corpus written with a header file under another name does not read until
the file is renamed. No implementation writes an unpacked corpus yet, so no
such corpus exists.
