# ADR.37: The fingerprint holds the corpus's two seeds in one map, `seeds`, under `document` and `line`

- Status: approved
- Date: 2026-11-26
- Merge request: https://gitlab.creature-workshop.com/ksoft/strata/-/merge_requests/112
- Implementation: STRATA-263

## Context

A corpus has two seeds, and every LID in it is drawn from them
([ADR.9@strata](../000009-ecuyer1988-doc-line/adr.md)). The records write
them in the fingerprint in two ways.
[ADR.5@strata](../000005-the-header/adr.md) shows a list, `seeds`, in which
only the order says which seed is which.
[ADR.11@strata](../000011-lids-from-number-and-place/adr.md) names them as
two keys of the fingerprint, `doc-seed` and `line-seed`, beside `rng`,
`closed`, `version` and `uses`.

A list lets a writer swap the two seeds, and every LID drawn from swapped
seeds is well formed and wrong. Two separate keys remove that risk, but
they no longer read as one value, and the seeds together are the corpus's
identity. The first verb that writes a header has to choose one form.

## Decision

The fingerprint holds the seeds in one member, `seeds`, a map with two
`int` members, `document` and `line`:

```
0."fingerprint":map
1."seeds":map
2."document":int=1299709
2."line":int=104729
1."rng":str="ecuyer1988-doc-line"
```

- `document` is the seed ADR.9 calls `doc-seed`, from 1 to 2147483398.
  `line` is the seed it calls `line-seed`, from 1 to 2147483562.
- A fingerprint MUST hold both members.
- ADR.11's `doc-seed` and `line-seed` are withdrawn as keys of the
  fingerprint, and so is ADR.5's `seeds` list. The rest of both records
  stands.
- `doc-seed` and `line-seed` stay the names of the two numbers in a
  generator's definition, and in a tool's arguments and messages.
- A GID is unchanged: the document seed as eight hex characters, then the
  line seed, a `.`, and the LID.

## Consequences

The seeds are one value with two named parts. A tool reads them from the
header at `.fingerprint.seeds`, and a verb that takes that map cannot have
its seeds swapped at the call site.

The header is one line longer, so each line after the seeds draws the LID
of the next place. No header is at rest yet, so no corpus is rewritten,
and grammar 1 has this one way to write the seeds. A reader refuses a
fingerprint that writes them any other way.

Recovery ([ADR.27@strata](../000027-the-root/adr.md)) finds the same two
numbers as before and writes them back under `seeds`.
