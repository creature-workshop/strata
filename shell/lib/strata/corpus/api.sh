#!/bin/sh

. "$STRATA_DIR/corpus/constants.sh"
. "$STRATA_DIR/corpus/new.sh"
. "$STRATA_DIR/corpus/add.sh"
. "$STRATA_DIR/corpus/files.sh"
. "$STRATA_DIR/corpus/handle.sh"
. "$STRATA_DIR/corpus/header.sh"
. "$STRATA_DIR/corpus/open.sh"
. "$STRATA_DIR/corpus/create.sh"
. "$STRATA_DIR/corpus/write.sh"

: <<'MODULE'
The corpus verbs. A corpus is a header and the documents the header lists
(ADR.5@strata). Unpacked, it is a directory: the header in the file
__header__.strh at the root, and each document in a file at its toc path
(ADR.16@strata, ADR.40@strata).

Two verbs work on a header and touch no file:

  strata__corpus__new     the header of a new corpus, from its two seeds
  strata__corpus__add     a corpus header with a document added to its index and toc

Four verbs work on an unpacked corpus in a directory. create and open
answer the corpus, a value the caller keeps and gives to the other two. The
value is a reference and holds no copy of the header, so every verb reads
the header where it is at rest (ADR.43@strata):

  strata__corpus__create  a new corpus in a directory, which is its header's file
  strata__corpus__open    the corpus in a directory
  strata__corpus__header  the header of a corpus, as it is now
  strata__corpus__write   a document written into a corpus, and its header with it

SILT's silt__from_strh reads a document's file back as the document that
was written.

shell/lib/strata/api.sh loads this file.
MODULE
