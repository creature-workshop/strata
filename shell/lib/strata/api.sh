#!/bin/sh

. "$SILT_DIR/api.sh"
. "$STRATA_DIR/corpus/api.sh"

: <<'MODULE'
Strata's own verbs, above SILT: what a caller needs to write a Strata
corpus from SILT documents. The verbs for a corpus are in
shell/lib/strata/corpus, and its api.sh lists them.

Every verb answers in the variable the caller names first, as a SILT verb
does. The module calls SILT through its silt__ verbs only.

The program that sources this file sets two variables first: STRATA_DIR,
the directory this file is in, and SILT_DIR, the directory of SILT's
api.sh. This file loads SILT and the corpus verbs from them, and works out
nothing for itself.
MODULE

: <<'FUN'
Reports a failure of this module and returns 1, so a caller under set -e
stops and one without it reads the status.

args:
  $1  What went wrong, one line
FUN
__strata__fail() {
  error "strata: $1"
  return 1
}
