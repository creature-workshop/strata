#!/bin/sh

: <<'MODULE'
strata__corpus__header: the header of a corpus, read where it is at rest.
MODULE

# CONST: What a message puts between the names of two features.
__strata__corpus__header__BETWEEN_NAMES=', '

: <<'PUB_FUN'
Answers the header of a corpus as a SILT document: what __header__.strh
in the corpus's root directory holds (ADR.40@strata), each line without
its LID. The file is read on every call, so the answer is the header as
it is now (ADR.43@strata).

Refuses a document that is not a corpus, a directory that has no
__header__.strh, a header that lacks the fingerprint, the index or the toc,
and a corpus that uses a feature these verbs do not support, naming the
feature (ADR.14@strata). The verbs support the eight natural primitives,
the generator ecuyer1988-doc-line, the toc, the keyless line and a closed
index.

  strata__corpus__create corpus /srv/runs 1299709 104729
  strata__corpus__header header "$corpus"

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
    0."toc":list

args:
  $1  The name of the variable to answer in
  $2  The corpus

registers:
  __strata__corpus__header__SUPPORTED  The features these verbs support, a list of str
PUB_FUN
strata__corpus__header() {
  __strata__corpus__handle__root "${2:-}" || return 1
  __strata__corpus__header__require_file "$__strata__corpus__ROOT" || return 1

  silt__from_strh __strata__corpus__header__read < "$__strata__corpus__FILE" || return 1
  __strata__corpus__header__require_parts "$__strata__corpus__header__read" || return 1
  __strata__corpus__header__require_features "$__strata__corpus__header__read" || return 1

  silt__read "${1:-}" "$__strata__corpus__header__read"
}

: <<'FUN'
Sets __strata__corpus__FILE to the header's file under a root directory,
and refuses a directory that has no such file.

args:
  $1  The corpus's root directory
FUN
__strata__corpus__header__require_file() {
  __strata__corpus__file_at "$1" "$__strata__corpus__HEADER_PATH"
  if [ ! -f "$__strata__corpus__FILE" ]; then
    __strata__fail "no corpus is at $1: it has no $__strata__corpus__HEADER_PATH$__strata__corpus__FILE_ENDING"
    return 1
  fi
}

: <<'FUN'
Refuses a document that lacks one of the three parts of a corpus header:
the fingerprint, the index and the toc (ADR.5@strata, ADR.10@strata).

args:
  $1  The document
FUN
__strata__corpus__header__require_parts() {
  __strata__corpus__header__require_part "$1" "$__strata__corpus__KEY_FINGERPRINT" || return 1
  __strata__corpus__header__require_part "$1" "$__strata__corpus__KEY_INDEX" || return 1
  __strata__corpus__header__require_part "$1" "$__strata__corpus__KEY_TOC" || return 1
}

: <<'FUN'
Refuses a document that has no part of the name.

args:
  $1  The document
  $2  The part's key
FUN
__strata__corpus__header__require_part() {
  silt__has __strata__corpus__header__require_part__found "$1" ".$2" || return 1
  if [ "$__strata__corpus__header__require_part__found" = false ]; then
    __strata__fail "not a corpus header: it has no $2"
    return 1
  fi
}

: <<'FUN'
Refuses a header whose uses list a feature these verbs do not support,
naming each such feature (ADR.14@strata).

  uses ["ecuyer1988-doc-line","toc"]            ->  returns 0
  uses ["ecuyer1988-doc-line","toc","digest"]   ->  fails, naming digest

args:
  $1  The header
FUN
__strata__corpus__header__require_features() {
  __strata__corpus__header__supported || return 1
  silt__arr __strata__corpus__header__require_features__none || return 1
  silt__get __strata__corpus__header__require_features__uses "$1" \
    ".$__strata__corpus__KEY_FINGERPRINT.$__strata__corpus__KEY_USES" \
    --default "$__strata__corpus__header__require_features__none" \
    || return 1

  silt__difference __strata__corpus__header__require_features__lacking \
    "$__strata__corpus__header__require_features__uses" \
    "$__strata__corpus__header__SUPPORTED" \
    || return 1
  silt__join __strata__corpus__header__require_features__names \
    "$__strata__corpus__header__require_features__lacking" \
    "$__strata__corpus__header__BETWEEN_NAMES" \
    || return 1

  if [ -n "$__strata__corpus__header__require_features__names" ]; then
    __strata__fail "the corpus uses what these verbs do not support: $__strata__corpus__header__require_features__names"
    return 1
  fi
}

: <<'FUN'
Sets __strata__corpus__header__SUPPORTED to the features these verbs
support besides the eight natural primitives, which no corpus lists
(ADR.39@strata): the generator, the toc, the keyless line and a closed
index.
FUN
__strata__corpus__header__supported() {
  silt__str __strata__corpus__header__supported__generator "$__strata__corpus__GENERATOR" || return 1
  silt__str __strata__corpus__header__supported__toc "$__strata__corpus__FEATURE_TOC" || return 1
  silt__str __strata__corpus__header__supported__keyless "$__strata__corpus__FEATURE_KEYLESS_LINE" || return 1
  silt__str __strata__corpus__header__supported__closed "$__strata__corpus__FEATURE_CLOSED" || return 1

  silt__arr __strata__corpus__header__SUPPORTED \
    "$__strata__corpus__header__supported__generator" \
    "$__strata__corpus__header__supported__toc" \
    "$__strata__corpus__header__supported__keyless" \
    "$__strata__corpus__header__supported__closed"
}
