#!/bin/sh

: <<'MODULE'
The files of an unpacked corpus (ADR.16@strata): where the corpus keeps
each one, and how the corpus verbs write one. The header is the file
__header__.strh in the corpus's root directory (ADR.40@strata). A document
is the file at its toc path under the root, with the ending .strh
(ADR.10@strata).
MODULE

: <<'FUN'
Sets __strata__corpus__FILE to the file a corpus keeps at a path.

  __strata__corpus__file_at /srv/runs jobs/2026-09   ->  FILE=/srv/runs/jobs/2026-09.strh
  __strata__corpus__file_at /srv/runs __header__     ->  FILE=/srv/runs/__header__.strh

args:
  $1  The corpus's root directory
  $2  A document's toc path, or __header__ for the header
FUN
__strata__corpus__file_at() {
  __strata__corpus__FILE="$1/$2$__strata__corpus__FILE_ENDING"
}

: <<'FUN'
Refuses a call that gives no root directory.

args:
  $1  The root directory
FUN
__strata__corpus__require_root() {
  if [ -z "$1" ]; then
    __strata__fail "a corpus is in a root directory, and none was given"
    return 1
  fi
}

: <<'FUN'
Writes a corpus's header into the corpus as its file __header__.strh, the
header being document 0 (ADR.10@strata, ADR.40@strata).

args:
  $1  The corpus's root directory
  $2  The header, a SILT document
FUN
__strata__corpus__store_header() {
  __strata__corpus__store "$1" "$2" "$2" "$__strata__corpus__HEADER_PATH" "$__strata__corpus__HEADER_NUMBER"
}

: <<'FUN'
Writes a SILT document into a corpus as .strh text that ends in a newline
(ADR.19@strata). Each line gets the LID drawn from the header's two seeds,
the document's number and the line's place (ADR.11@strata). Makes the
directories the file is under when they do not exist, and writes over a
file that is already at the path.

args:
  $1  The corpus's root directory
  $2  The corpus's header, a SILT document
  $3  The SILT document to write
  $4  The document's toc path, or __header__ for the header
  $5  The document's number in the corpus, 0 for the header
FUN
__strata__corpus__store() {
  silt__string __strata__corpus__store__document_seed "$2" \
    ".$__strata__corpus__KEY_FINGERPRINT.$__strata__corpus__KEY_SEEDS.$__strata__corpus__KEY_DOCUMENT_SEED" \
    || return 1
  silt__string __strata__corpus__store__line_seed "$2" \
    ".$__strata__corpus__KEY_FINGERPRINT.$__strata__corpus__KEY_SEEDS.$__strata__corpus__KEY_LINE_SEED" \
    || return 1
  silt__to_strh __strata__corpus__store__text "$3" \
    "$__strata__corpus__store__document_seed" \
    "$__strata__corpus__store__line_seed" \
    "$5" \
    || return 1

  __strata__corpus__file_at "$1" "$4"
  mkdir -p "${__strata__corpus__FILE%/*}" || return 1
  printf '%s\n' "$__strata__corpus__store__text" > "$__strata__corpus__FILE"
}
