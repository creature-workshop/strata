# ADR.39: A corpus's `uses` never lists one of the eight natural primitives of grammar 1

- Status: approved
- Date: 2026-11-27
- Merge request: https://gitlab.creature-workshop.com/ksoft/strata/-/merge_requests/114
- Argued from: https://gitlab.creature-workshop.com/ksoft/strata/-/merge_requests/111
- Implementation: STRATA-263

## Context

[ADR.14@strata](../000014-the-version/adr.md) gives a corpus's fingerprint
`uses`, the features the corpus uses, and says a writer lists every feature
it wrote. A tool refuses a corpus that uses a feature the tool lacks.

The eight natural primitives of
[ADR.3@strata](../000003-natural-primitives/adr.md) are features of grammar
1, so a writer lists each one a document uses. That tells a reader nothing.
The header is itself written with five of them, so a reader that has
reached `uses` has already read them, and no tool reads Strata without all
eight.

## Decision

- The eight natural primitives of ADR.3 are the **floor**: `null`, `map`,
  `list`, `str`, `bool`, `int`, `float` and `time-rfc3339-utc`. A tool that
  reads or writes Strata MUST support all eight.
- A writer MUST NOT list one of the eight in `uses`. It lists every other
  feature it wrote, as ADR.14 says: the generator, a part of the header such
  as `toc`, and a rule such as `keyless-line`.

  ```
  1."uses":list
  2.0:str="ecuyer1988-doc-line"
  2.1:str="toc"
  2.2:str="keyless-line"
  ```

- A reader MUST NOT refuse a document because it has a type of the floor
  that `uses` does not list.
- A natural primitive that a later ADR adds is not part of the floor. A
  writer lists it when the corpus uses it. `ref`
  ([ADR.24@strata](../000024-the-ref/adr.md)) is one.
- This withdraws two rules of ADR.14 for the eight types and for nothing
  else: that a writer lists every feature it wrote, and that a reader
  refuses a feature the corpus did not declare.

## Consequences

A corpus of plain documents lists two features, its generator and `toc`,
whatever types its documents have. `uses` gets longer only when the corpus
uses something a tool might lack.

The floor cannot be retired the way ADR.14 retires a feature. A tool drops a
feature by no longer supporting it, and only the corpora that list it are
refused. No corpus lists a type of the floor, so a tool that dropped one
would read some corpora wrongly and refuse none. The eight types stay for
as long as the grammar does.

The index still records which types each key takes
([ADR.5@strata](../000005-the-header/adr.md)), so a tool can still learn
which types a corpus has without reading its documents.
