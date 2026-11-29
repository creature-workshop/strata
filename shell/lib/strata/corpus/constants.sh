#!/bin/sh

: <<'MODULE'
The names and numbers a corpus header is written with (ADR.5@strata), each
defined once for the corpus verbs. corpus/awk/header_names.awk defines the
same keys and features for the awk programs, and the two files agree: the
corpus-add golden adds a document to a header that strata__corpus__new
made, and fails when they differ.
MODULE

# CONST: The key of the header part that says how the corpus is written.
__strata__corpus__KEY_FINGERPRINT='fingerprint'

# CONST: The key of the header part that lists each key the documents use.
__strata__corpus__KEY_INDEX='index'

# CONST: The key of the header part that lists the documents.
__strata__corpus__KEY_TOC='toc'

# CONST: The fingerprint's key for the two seeds (ADR.37@strata).
__strata__corpus__KEY_SEEDS='seeds'

# CONST: The key of the document seed in the seeds.
__strata__corpus__KEY_DOCUMENT_SEED='document'

# CONST: The key of the line seed in the seeds.
__strata__corpus__KEY_LINE_SEED='line'

# CONST: The fingerprint's key for the generator's name.
__strata__corpus__KEY_GENERATOR='rng'

# CONST: The fingerprint's key for whether the index takes no new key (ADR.8@strata).
__strata__corpus__KEY_CLOSED='closed'

# CONST: The fingerprint's key for the grammar's version (ADR.14@strata).
__strata__corpus__KEY_VERSION='version'

# CONST: The fingerprint's key for the features the corpus uses (ADR.14@strata).
__strata__corpus__KEY_USES='uses'

# CONST: The generator a new corpus draws its LIDs with (ADR.9@strata), which is also the feature its uses list.
__strata__corpus__GENERATOR='ecuyer1988-doc-line'

# CONST: The feature a corpus lists in its uses for having a toc (ADR.14@strata).
__strata__corpus__FEATURE_TOC='toc'

# CONST: The grammar a new corpus is written under (ADR.14@strata).
__strata__corpus__GRAMMAR_VERSION=1

# CONST: The largest document seed, one less than the generator's document modulus (ADR.9@strata).
__strata__corpus__DOCUMENT_SEED_MAX=2147483398

# CONST: The largest line seed, one less than the generator's line modulus (ADR.9@strata).
__strata__corpus__LINE_SEED_MAX=2147483562
