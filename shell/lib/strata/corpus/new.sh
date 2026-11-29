#!/bin/sh

: <<'MODULE'
strata__corpus__new: the header of a new corpus, from its two seeds.
MODULE

: <<'PUB_FUN'
Answers the header of a new corpus as a SILT document (ADR.5@strata). The
fingerprint has the two seeds as a map (ADR.37@strata), the generator
ecuyer1988-doc-line that draws LIDs from them (ADR.9@strata, ADR.11@strata),
closed as false (ADR.8@strata), grammar version 1, and the features the
corpus uses so far: the generator and the toc (ADR.14@strata). The index
and the toc are empty lists. strata__corpus__add adds a document to the header,
and silt__to_strh writes the header as document 0 of its corpus.

Refuses a seed that is not an int in its range. A seed is read as SILT
reads a value, so one with a zero in front, such as 0012, is no int.

  strata__corpus__new header 1299709 104729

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

  strata__corpus__new header 0 104729
    ->  refused: the document seed is an int from 1 to 2147483398, not '0'

args:
  $1  The name of the variable to answer in
  $2  The document seed, 1 to 2147483398
  $3  The line seed, 1 to 2147483562

registers:
  __strata__corpus__new__FINGERPRINT  The fingerprint of the header being built
  __strata__corpus__new__SEEDS        The map of the two seeds
  __strata__corpus__new__GENERATOR    The generator's name, as a str
  __strata__corpus__new__USES         The features the new corpus uses
  __strata__corpus__new__SEED_FITS    Whether the seed last checked is in its range
  __strata__corpus__new__IS_INT       Whether the text last read is one int
  __strata__corpus__new__INT          The int last read, as a document
PUB_FUN
strata__corpus__new() {
  __strata__corpus__new__require_document_seed "${2:-}" || return 1
  __strata__corpus__new__require_line_seed "${3:-}" || return 1

  __strata__corpus__new__fingerprint "$2" "$3" || return 1
  silt__arr __strata__corpus__new__empty || return 1
  silt__obj "${1:-}" \
    "$__strata__corpus__KEY_FINGERPRINT" "$__strata__corpus__new__FINGERPRINT" \
    "$__strata__corpus__KEY_INDEX" "$__strata__corpus__new__empty" \
    "$__strata__corpus__KEY_TOC" "$__strata__corpus__new__empty"
}

: <<'FUN'
Sets __strata__corpus__new__FINGERPRINT to the fingerprint of a new corpus: the
seeds as a map, the generator, closed as false, the grammar's version, and
the features a corpus with no documents uses.

args:
  $1  The document seed
  $2  The line seed
FUN
__strata__corpus__new__fingerprint() {
  __strata__corpus__new__seeds "$1" "$2" || return 1
  __strata__corpus__new__uses || return 1
  silt__bool __strata__corpus__new__fingerprint__closed false || return 1
  silt__read __strata__corpus__new__fingerprint__version "$__strata__corpus__GRAMMAR_VERSION" || return 1

  silt__obj __strata__corpus__new__FINGERPRINT \
    "$__strata__corpus__KEY_SEEDS" "$__strata__corpus__new__SEEDS" \
    "$__strata__corpus__KEY_GENERATOR" "$__strata__corpus__new__GENERATOR" \
    "$__strata__corpus__KEY_CLOSED" "$__strata__corpus__new__fingerprint__closed" \
    "$__strata__corpus__KEY_VERSION" "$__strata__corpus__new__fingerprint__version" \
    "$__strata__corpus__KEY_USES" "$__strata__corpus__new__USES"
}

: <<'FUN'
Sets __strata__corpus__new__SEEDS to the map of the two seeds
(ADR.37@strata).

args:
  $1  The document seed
  $2  The line seed
FUN
__strata__corpus__new__seeds() {
  silt__read __strata__corpus__new__seeds__document "$1" || return 1
  silt__read __strata__corpus__new__seeds__line "$2" || return 1

  silt__obj __strata__corpus__new__SEEDS \
    "$__strata__corpus__KEY_DOCUMENT_SEED" "$__strata__corpus__new__seeds__document" \
    "$__strata__corpus__KEY_LINE_SEED" "$__strata__corpus__new__seeds__line"
}

: <<'FUN'
Sets __strata__corpus__new__GENERATOR to the generator's name as a str, and
__strata__corpus__new__USES to the features a corpus with no documents
uses: the generator and the toc.
FUN
__strata__corpus__new__uses() {
  silt__str __strata__corpus__new__GENERATOR "$__strata__corpus__GENERATOR" || return 1
  silt__str __strata__corpus__new__uses__toc "$__strata__corpus__FEATURE_TOC" || return 1

  silt__arr __strata__corpus__new__USES \
    "$__strata__corpus__new__GENERATOR" \
    "$__strata__corpus__new__uses__toc"
}

: <<'FUN'
Refuses a document seed that is not an int from 1 to the largest one.

args:
  $1  The value
FUN
__strata__corpus__new__require_document_seed() {
  __strata__corpus__new__seed_fits "$1" "$__strata__corpus__DOCUMENT_SEED_MAX"
  if [ "$__strata__corpus__new__SEED_FITS" = false ]; then
    __strata__fail "the document seed is an int from 1 to $__strata__corpus__DOCUMENT_SEED_MAX, not '$1'"
    return 1
  fi
}

: <<'FUN'
Refuses a line seed that is not an int from 1 to the largest one.

args:
  $1  The value
FUN
__strata__corpus__new__require_line_seed() {
  __strata__corpus__new__seed_fits "$1" "$__strata__corpus__LINE_SEED_MAX"
  if [ "$__strata__corpus__new__SEED_FITS" = false ]; then
    __strata__fail "the line seed is an int from 1 to $__strata__corpus__LINE_SEED_MAX, not '$1'"
    return 1
  fi
}

: <<'FUN'
Sets __strata__corpus__new__SEED_FITS to true when the value is an int from
1 to the largest a seed may be, and to false otherwise. The value is read
as SILT reads a number, so one with a zero in front is no int.

  __strata__corpus__new__seed_fits 104729 2147483562       ->  SEED_FITS=true
  __strata__corpus__new__seed_fits 0012 2147483562         ->  SEED_FITS=false
  __strata__corpus__new__seed_fits 2147483563 2147483562   ->  SEED_FITS=false

args:
  $1  The value
  $2  The largest it may be
FUN
__strata__corpus__new__seed_fits() {
  __strata__corpus__new__SEED_FITS=false

  __strata__corpus__new__read_int "$1"
  if [ "$__strata__corpus__new__IS_INT" = false ]; then
    return 0
  fi

  silt__read __strata__corpus__new__seed_fits__most "$2" || return 1
  silt__is_positive __strata__corpus__new__seed_fits__positive "$__strata__corpus__new__INT" || return 1
  silt__number__lte __strata__corpus__new__seed_fits__within \
    "$__strata__corpus__new__INT" \
    "$__strata__corpus__new__seed_fits__most" \
    || return 1

  if [ "$__strata__corpus__new__seed_fits__positive" = true ] && [ "$__strata__corpus__new__seed_fits__within" = true ]; then
    __strata__corpus__new__SEED_FITS=true
  fi
}

: <<'FUN'
Reads a text as SILT reads a value. Sets __strata__corpus__new__IS_INT to
true and __strata__corpus__new__INT to the document when the text is one
int, and sets __strata__corpus__new__IS_INT to false otherwise.

  __strata__corpus__new__read_int 104729   ->  IS_INT=true  INT='0.:int=104729'
  __strata__corpus__new__read_int 0012     ->  IS_INT=false
  __strata__corpus__new__read_int 1.5      ->  IS_INT=false

args:
  $1  The text
FUN
__strata__corpus__new__read_int() {
  __strata__corpus__new__IS_INT=false

  if ! silt__read __strata__corpus__new__INT "$1"; then
    return 0
  fi

  silt__is_integer __strata__corpus__new__IS_INT "$__strata__corpus__new__INT"
}
