#!/bin/sh

. "$STRATA_DIR/corpus/constants.sh"
. "$STRATA_DIR/corpus/new.sh"
. "$STRATA_DIR/corpus/add.sh"

: <<'MODULE'
The corpus verbs. A corpus is a header and the documents the header lists
(ADR.5@strata). A caller makes the header of a new corpus, adds each
document to it before the document's first line is written (ADR.10@strata),
and writes the header and the documents with SILT's silt__to_strh.

  strata__corpus__new  the header of a new corpus, from its two seeds
  strata__corpus__add  a corpus header with a document added to its index and toc

shell/lib/strata/api.sh loads this file.
MODULE
