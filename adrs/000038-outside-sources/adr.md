# ADR.38: A history entry records a read of an outside source by its channel and its id, and stores what the run read as blobs

- Status: approved
- Date: 2026-11-27
- Merge request: https://gitlab.creature-workshop.com/ksoft/strata/-/merge_requests/113
- Argued from: https://linear.app/grand-cluster-city/issue/STRATA-270
- Implementation: not started

## Context

A history entry lists what a run read, and
[ADR.18@strata](../000018-the-history/adr.md) lets it list only a corpus.
Most computations start by reading something that is not a corpus, such as
an API or a log on a build host, and nothing records where those bytes came
from.

Two corpora that read the same source should be able to find that out
without knowing about each other, so the id must be one that both arrive at
separately. A certificate vouches that a server answers for a host name, and
an SSH host key identifies a machine.

## Decision

An **outside source** is anything a run reads that is not a corpus. The
`read` list of a history entry has one map for each read of one.

```
2."read":list
3.0:map
4."channel":str="https"
4."source":str="api.example.com"
4."arguments":list
5.0:str="GET"
5.1:str="/2/users/123/followers?max_results=100"
4."evidence":ref=sha256:9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08
4."received":ref=sha256:2c26b46b68ffc68ff99b453c1d30413413422d706483bfa0f98a5e886266e7ae
```

- `channel` says how the run reached the source, and decides what `source`
  is:
  - `https`: the host name the request was made to, in lowercase, followed
    by `:` and the port when the port is not 443. The writer MUST have
    verified the server's certificate against that name.
  - `ssh`: the digest of the host's public key in its wire form, written as
    [ADR.17@strata](../000017-the-digest/adr.md) writes a digest. OpenSSH
    prints the same hash, in base64, as the key's fingerprint.
- `arguments` is the rest of what the run asked for, as a list of `str`:
  for `https` the method and then the path with its query, for `ssh` the
  words of the command run on the host. A writer MUST NOT write a
  credential there.
- `evidence` is a `ref` ([ADR.24@strata](../000024-the-ref/adr.md)) to what
  identified the source: the server's own certificate in DER for `https`,
  the host's public key for `ssh`.
- `received` is a `ref` to the bytes the source returned, unchanged. A run
  MAY leave it out.
- A history entry MAY contain a `ref`. A stratum stores the blob as
  [ADR.30@strata](../000030-pack-blobs/adr.md) stores one that a document
  refers to.
- Two reads have the same source when their `channel` and `source` are
  equal. A reader MUST NOT treat sources that differ as one.

## Consequences

A tool that traces a value back to its inputs reaches an entry that says
where the bytes came from. A step can be run again from
`received` without asking the source a second time.

A server that takes a new name, or a machine that takes a new key, becomes a
new source. That is intended: data read before and after the change may not
be comparable. A source that changes what it returns and keeps its name
keeps its id, and only `received` shows the difference.

[ADR.15@strata](../000015-the-pack/adr.md) puts the whole header in every
stratum, so an entry has two digests and no bytes.
