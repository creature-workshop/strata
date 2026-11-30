#!/bin/sh

: <<'MODULE'
A corpus as the corpus verbs answer one and take one (ADR.43@strata). It is
a reference: it says which corpus is meant, and it holds no copy of the
header. A caller keeps it for as long as it works on the corpus, gives it
to each verb, and never reads inside it.
MODULE

: <<'FUN'
Answers the corpus at a root directory.

args:
  $1  The name of the variable to answer in
  $2  The root directory
FUN
__strata__corpus__handle() {
  silt__str __strata__corpus__handle__root "$2" || return 1
  silt__obj "$1" "$__strata__corpus__KEY_ROOT" "$__strata__corpus__handle__root"
}

: <<'FUN'
Sets __strata__corpus__ROOT to the root directory a corpus refers to.
Refuses a document that is not a corpus.

args:
  $1  The corpus
FUN
__strata__corpus__handle__root() {
  silt__string __strata__corpus__ROOT "$1" ".$__strata__corpus__KEY_ROOT" || return 1

  if [ -z "$__strata__corpus__ROOT" ]; then
    __strata__fail 'not a corpus: it is not what create and open answer'
    return 1
  fi
}
