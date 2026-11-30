# ADR.41: A corpus's unpacked directory stands beside its packed file, under the file's name without `.strata`

- Status: approved
- Date: 2026-11-29
- Merge request: https://gitlab.creature-workshop.com/ksoft/strata/-/merge_requests/119
- Argued from: https://gitlab.creature-workshop.com/ksoft/strata/-/merge_requests/117
- Implementation: not started

## Context

[ADR.15@strata](../000015-the-pack/adr.md) makes a `.strata` file a corpus at
rest. [ADR.16@strata](../000016-two-document-forms-one-corpus-form/adr.md) and
[ADR.40@strata](../000040-the-header-file/adr.md) make an unpacked corpus a
directory, with its header in `__header__.strh`. A tool that packs or
unpacks moves one corpus between the two forms.

No record says where one form stands relative to the other, or what either
is called. Two tools can unpack the same file into different places, and a
person who finds a directory cannot tell which file it came from. The
figures of [ADR.26@strata](../000026-recovery/adr.md) draw `a.strata` and
`a/` as one corpus, and a figure is not a rule.

## Decision

- A corpus's packed file and its unpacked directory have the same parent
  directory and the same name. The file has the ending `.strata`, and the
  directory has no ending.

  ```
  runs.strata               the corpus, packed
  runs/                     the same corpus, unpacked
  runs/__header__.strh
  runs/jobs/2026-09.strh
  ```

- A tool that unpacks `<name>.strata` MUST write the directory `<name>`
  beside the file, unless its caller names another directory.
- A tool that packs the directory `<name>` MUST write the file
  `<name>.strata` beside the directory, unless its caller names another
  file.
- A corpus MAY exist in one form alone. A file with no directory beside
  it, or a directory with no file beside it, is a whole corpus.
- The name is not part of the corpus. Nothing in the header records it.

## Consequences

Someone who sees `runs.strata` and `runs/` knows that they are one corpus
without opening either. A tool that is given one of them finds the other at
a known path, with no search and no argument.

Renaming or moving the file and the directory together changes no line and
no id, because the name is in neither.

A verb that reads or writes an unpacked corpus takes the directory as its
root, as it did before this record. The rule is for the tools that pack and
unpack, and it changes nothing inside either form.

Both forms can be present at once, and they can differ: a run appends to
the directory after the file was packed. This record does not say which one
a reader takes then.
