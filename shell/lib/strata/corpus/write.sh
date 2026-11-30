#!/bin/sh

: <<'MODULE'
strata__corpus__write: a document written into an unpacked corpus.
MODULE

: <<'PUB_FUN'
Writes a SILT document into a corpus, and answers the document's number:
its place in the corpus's toc, counted from 1 (ADR.10@strata).

The verb reads the header where it is at rest, and writes it back first,
with the document added as strata__corpus__add adds it, so the document
has its toc entry before its first line (ADR.10@strata). The document is
written at its path under the root with the ending .strh, and its LIDs are
drawn from the header's seeds and its number (ADR.11@strata).

Refuses what strata__corpus__header and strata__corpus__add refuse, and a
path where a file is that the toc does not list. A refused call writes
nothing.

  strata__corpus__create corpus /srv/runs 1299709 104729
  strata__corpus__write number "$corpus" '0."name":str="build"' jobs/2026-09
    ->  number=1

  /srv/runs/jobs/2026-09.strh is:
    67e924b179c7e1f3 0."name":str="build"

  strata__corpus__header header "$corpus"

  header has, in its index and its toc:
    0."index":list
    1.0:map
    2."key":str="name"
    2."takes":list
    3.0:str="str"
    0."toc":list
    1.0:map
    2."path":str="jobs/2026-09"
    2."lines":int=1

args:
  $1  The name of the variable to answer in
  $2  The corpus, as create or open answered it
  $3  The SILT document to write
  $4  The document's path under the root, without a file ending

registers:
  __strata__corpus__write__ROOT    The corpus's root directory
  __strata__corpus__write__HEADER  The header with the document added
  __strata__corpus__write__NUMBER  The document's number
PUB_FUN
strata__corpus__write() {
  strata__corpus__header __strata__corpus__write__before "${2:-}" || return 1
  __strata__corpus__write__ROOT="$__strata__corpus__ROOT"

  strata__corpus__add __strata__corpus__write__HEADER \
    "$__strata__corpus__write__before" \
    "${3:-}" \
    "${4:-}" \
    || return 1
  __strata__corpus__write__require_no_file "$__strata__corpus__write__ROOT" "$4" || return 1
  __strata__corpus__write__number "${1:-}" "$__strata__corpus__write__HEADER" || return 1

  __strata__corpus__store_header "$__strata__corpus__write__ROOT" "$__strata__corpus__write__HEADER" || return 1
  __strata__corpus__store "$__strata__corpus__write__ROOT" \
    "$__strata__corpus__write__HEADER" \
    "$3" \
    "$4" \
    "$__strata__corpus__write__NUMBER"
}

: <<'FUN'
Refuses a path where the corpus's root directory already has a file. The
caller has checked that the toc lists no document at the path, so the file
belongs to no document of the corpus.

args:
  $1  The corpus's root directory
  $2  The document's path
FUN
__strata__corpus__write__require_no_file() {
  __strata__corpus__file_at "$1" "$2"
  if [ -e "$__strata__corpus__FILE" ]; then
    __strata__fail "a file is already at $__strata__corpus__FILE, and the toc lists no document there"
    return 1
  fi
}

: <<'FUN'
Answers the number of the document a header lists last, which is the length
of the header's toc (ADR.10@strata), and sets
__strata__corpus__write__NUMBER to it.

  a header whose toc has two entries   ->  2

args:
  $1  The name of the variable to answer in
  $2  The header
FUN
__strata__corpus__write__number() {
  silt__get __strata__corpus__write__number__toc "$2" ".$__strata__corpus__KEY_TOC" || return 1
  silt__len __strata__corpus__write__NUMBER "$__strata__corpus__write__number__toc" || return 1
  silt__len "$1" "$__strata__corpus__write__number__toc"
}
