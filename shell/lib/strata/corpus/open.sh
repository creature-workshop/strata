#!/bin/sh

: <<'MODULE'
strata__corpus__open: the unpacked corpus in a directory, opened.
MODULE

: <<'PUB_FUN'
Opens the unpacked corpus at a root directory, and answers the corpus: the
value that strata__corpus__header and strata__corpus__write take
(ADR.43@strata). No document is read.

Refuses a directory that has no corpus, and a corpus that
strata__corpus__header refuses.

  strata__corpus__open corpus /srv/runs
  strata__corpus__write number "$corpus" '0."name":str="build"' jobs/2026-09

  strata__corpus__open corpus /srv/notes
    ->  refused: no corpus is at /srv/notes: it has no __header__.strh

args:
  $1  The name of the variable to answer in
  $2  The corpus's root directory
PUB_FUN
strata__corpus__open() {
  __strata__corpus__require_root "${2:-}" || return 1
  __strata__corpus__handle __strata__corpus__open__corpus "$2" || return 1
  strata__corpus__header __strata__corpus__open__header "$__strata__corpus__open__corpus" || return 1

  silt__read "${1:-}" "$__strata__corpus__open__corpus"
}
