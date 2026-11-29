#!/bin/sh

: <<'MODULE'
strata__corpus__add: a corpus header with a document added to its index and
its toc.
MODULE

# CONST: The toc path that no document takes: the name of the header's own file, without its ending (ADR.40@strata).
# private-name-check: allow -- the name of a file, not of a shell function or variable
__strata__corpus__add__HEADER_PATH='__header__'

: <<'PUB_FUN'
Answers a corpus header with a SILT document added to it: the header to
write before the document's first line (ADR.10@strata). Nothing in the
header is removed or moved, and three parts get longer:

- The index gets an entry for each key that has none, and an entry takes
  each type its key carries (ADR.5@strata, ADR.13@strata).
- The fingerprint's uses get keyless-line when the document has a keyless
  line (ADR.14@strata). A natural primitive is never listed (ADR.39@strata).
- The toc gets the document's entry last: its path and its line count.

The document's number is the length of the answered header's toc. Refuses
a path the toc has, a path that has an empty, . or .. segment, the path
__header__, a header that is closed or lacks a part, a type no natural
primitive names, and a call with no document.

  strata__corpus__new header 1299709 104729
  strata__corpus__add header "$header" '0."name":str="build"' jobs/2026-09

  header is:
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
    1.0:map
    2."key":str="name"
    2."takes":list
    3.0:str="str"
    0."toc":list
    1.0:map
    2."path":str="jobs/2026-09"
    2."lines":int=1

  strata__corpus__add header "$header" '0."name":str="test"' jobs/2026-09
    ->  refused: the corpus already holds a document at jobs/2026-09

args:
  $1  The name of the variable to answer in
  $2  The header, a SILT document
  $3  The SILT document to add
  $4  The document's path under the corpus's root, without a file ending
PUB_FUN
strata__corpus__add() {
  __strata__corpus__add__require_document "${3:-}" || return 1
  __strata__corpus__add__require_path "${4:-}" || return 1

  silt__run "${1:-}" "$STRATA_DIR/corpus/awk/add.awk" "$3" \
    --with "${2:-}" \
    --arg path "$4" \
    --load "$SILT_DIR/awk/translators/strt/index.awk" \
    --load "$STRATA_DIR/corpus/awk/header_names.awk"
}

: <<'FUN'
Refuses a call that gives no document to add.

args:
  $1  The document
FUN
__strata__corpus__add__require_document() {
  if [ -z "$1" ]; then
    __strata__fail 'add takes a document after the header, and none was given'
    return 1
  fi
}

: <<'FUN'
Refuses a path that is not segments joined by /, or that has a segment
that is empty, . or .. (ADR.10@strata). Refuses the path __header__, which
is the name of the header's own file (ADR.40@strata).

  __strata__corpus__add__require_path jobs/2026-09   ->  returns 0
  __strata__corpus__add__require_path jobs/../x      ->  fails
  __strata__corpus__add__require_path __header__     ->  fails

args:
  $1  The path
FUN
__strata__corpus__add__require_path() {
  case "/$1/" in
    *//* | */./* | */../*)
      __strata__fail "a document's path is segments joined by /, none of them empty, . or .., not '$1'"
      return 1
      ;;
  esac

  if [ "$1" = "$__strata__corpus__add__HEADER_PATH" ]; then
    __strata__fail "the path $1 is the corpus's own header, and no document takes it"
    return 1
  fi
}
