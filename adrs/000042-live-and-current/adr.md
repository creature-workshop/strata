# ADR.42: Live means loaded, current means not superseded, and a corpus is loaded a piece at a time

- Status: approved
- Date: 2026-11-29
- Merge request: https://gitlab.creature-workshop.com/ksoft/strata/-/merge_requests/120
- Argued from: https://linear.app/grand-cluster-city/issue/STRATA-264
- Implementation: not started

## Context

[ADR.32@strata](../000032-silt/adr.md) names SILT "structured inline live
text": a document that a running program holds, in flight and not at rest.
[ADR.28@strata](../000028-supersedes/adr.md),
[ADR.29@strata](../000029-repack/adr.md) and
[ADR.30@strata](../000030-pack-blobs/adr.md) use `live` for something else:
a document that no later document supersedes. One word has two meanings.

The records also define a corpus only at rest, packed
([ADR.15@strata](../000015-the-pack/adr.md)) and unpacked
([ADR.16@strata](../000016-two-document-forms-one-corpus-form/adr.md)).
None says what a program holds of a corpus while it works, so none says
whether reading one document costs the whole corpus.

## Decision

- Data is **live** when a running program holds it in memory. Data is **at
  rest** when it is in a file of a corpus.
- A document is **current** when no later document supersedes it, and
  **superseded** otherwise.
- This withdraws `live` as ADR.28, ADR.29 and ADR.30 use it. Where those
  records say live, a reader should take it to mean `current`. Nothing
  else in them changes.
- A corpus is loaded a piece at a time, as its caller asks. The pieces are
  the header and each document.

  ```
  runs/jobs/2026-09.strh    live, in one variable
  runs/jobs/2026-10.strh    live, in a second variable
  runs/jobs/2026-11.strh    at rest
  runs/jobs/2026-12.strh    at rest
  ```

- Loading a document MUST NOT need another document. It needs the
  document's own file and, at most, the header.
- A verb hands its caller a live piece as a value: a document, or a
  corpus. The value is abstract. The caller keeps it, gives it back to a
  verb, and reads and changes it through verbs. A caller MUST NOT need to
  know how the value is written or what it holds.
- A tool MAY offer to load every document of a corpus in one call, and to
  save them in one call. That call MUST NOT be the only way to read or
  write a document.

## Consequences

Reading one document costs the header and that document, whatever the size
of the corpus. Work that nobody asked for is not done.

The corpus a caller holds is its reference to everything at rest. The
header's toc names every document, and a verb reaches each one through it.

Two documents of one corpus can be live at once while the rest is at rest.
Saving one writes that document and the header
([ADR.10@strata](../000010-the-toc/adr.md)), and reads and writes no other
document.

A caller can still load every document, one at a time or in one call
where a tool offers it.

A caller needs the verbs and not the format, as someone who edits a DOCX
needs the editor and not the layout of the file. How a value is written
can change without changing a caller.

[ADR.17@strata](../000017-the-digest/adr.md) uses current for a digest
that is up to date. A new record uses it only for a document that is not
superseded.
