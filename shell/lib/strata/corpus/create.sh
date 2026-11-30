#!/bin/sh

: <<'MODULE'
strata__corpus__create: a new unpacked corpus in a directory.
MODULE

: <<'PUB_FUN'
Makes a new unpacked corpus at a root directory, and answers the corpus:
the value that strata__corpus__header and strata__corpus__write take
(ADR.43@strata). The new corpus has no document. It is one file,
__header__.strh in the root directory (ADR.40@strata): the header that
strata__corpus__new makes from the two seeds, written as document 0. Makes
the root directory when it does not exist.

Refuses a root directory that already has a __header__.strh, and a seed
that strata__corpus__new refuses. A refused call writes nothing.

  strata__corpus__create corpus /srv/runs 1299709 104729
  strata__corpus__header header "$corpus"

  header is, and /srv/runs/__header__.strh holds it with a LID in front of
  each line:
    0."fingerprint":map
    1."seeds":map
    2."document":int=1299709
    2."line":int=104729
    1."rng":str="ecuyer1988-doc-line"
    1."closed":bool=false
    1."version":int=1
    1."uses":list
    2.0:str="ecuyer1988-doc-line"
    2.1:str="toc"
    0."index":list
    0."toc":list

  strata__corpus__create corpus /srv/runs 1299709 104729
    ->  refused: a corpus is already at /srv/runs

args:
  $1  The name of the variable to answer in
  $2  The corpus's root directory
  $3  The document seed, 1 to 2147483398
  $4  The line seed, 1 to 2147483562
PUB_FUN
strata__corpus__create() {
  __strata__corpus__require_root "${2:-}" || return 1
  __strata__corpus__create__require_no_corpus "$2" || return 1
  strata__corpus__new __strata__corpus__create__header "${3:-}" "${4:-}" || return 1
  __strata__corpus__handle "${1:-}" "$2" || return 1

  __strata__corpus__store_header "$2" "$__strata__corpus__create__header"
}

: <<'FUN'
Refuses a root directory that already has a corpus's header.

args:
  $1  The root directory
FUN
__strata__corpus__create__require_no_corpus() {
  __strata__corpus__file_at "$1" "$__strata__corpus__HEADER_PATH"
  if [ -e "$__strata__corpus__FILE" ]; then
    __strata__fail "a corpus is already at $1"
    return 1
  fi
}
