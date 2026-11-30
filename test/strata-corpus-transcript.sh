#!/bin/sh
# The calls of a golden fileset that work on an unpacked corpus in a
# directory. test/silt-transcript.sh sources this file and runs each of
# these calls through transcript__corpus_on_disk.
#
#   corpus-create <root> <document seed> <line seed>
#   corpus-open <root>
#   corpus-header $<corpus>
#   corpus-write $<corpus> $<document> <path>
#   corpus-file <root> <file>        the text of a file under the root
#   corpus-files <root>              the files under the root, sorted
#   corpus-from_strh <root> <file>   silt__from_strh on a file under the root
#
# A root is one word, a directory named from a scratch directory. The first
# of these calls makes the scratch directory and moves the transcript into
# it, and the transcript removes it when it ends. So every transcript
# starts with no corpus, and a corpus and a message name a root as the
# calls file writes it, the same on every run. Because the transcript
# moves, a fileset that uses these calls is run with api.sh named by its
# whole path.
#
# When a directory of the root's name is beside the calls file, the call
# first copies it into the scratch directory. A fileset keeps a corpus as a
# fixture that way, and no call writes into the checkout.
#
# corpus-header and corpus-write take the corpus that corpus-create or
# corpus-open answered, from a register.

# shellcheck disable=SC2034  # the golden driver reads GOLDEN_ANSWER and GOLDEN_STATUS

# The scratch directory, empty until a call needs it.
SCRATCH=''

# The directory the transcript started in, set when it moves into the
# scratch directory.
STARTED_IN=''

# The whole path of the directory of the calls file, set when the
# transcript moves into the scratch directory.
FIXTURES=''

# Runs one call, in the scratch directory.
transcript__corpus_on_disk() {
  __transcript__corpus_on_disk__verb="$1"
  shift
  transcript__enter_scratch

  case "$__transcript__corpus_on_disk__verb" in
    corpus-create) transcript__corpus_create "$@" ;;
    corpus-open) transcript__corpus_open "$@" ;;
    corpus-header) transcript__corpus_header "$@" ;;
    corpus-write) transcript__corpus_write "$@" ;;
    corpus-file) transcript__corpus_file "$@" ;;
    corpus-files) transcript__corpus_files "$@" ;;
    corpus-from_strh) transcript__corpus_from_strh "$@" ;;
  esac
}

# Runs create on a root and the seeds given.
transcript__corpus_create() {
  transcript__bring_fixture "${1:-}"
  golden__capture strata__corpus__create GOLDEN_ANSWER "$@"
}

# Runs open on a root.
transcript__corpus_open() {
  transcript__bring_fixture "${1:-}"
  golden__capture strata__corpus__open GOLDEN_ANSWER "$@"
}

# Runs header on a corpus.
transcript__corpus_header() {
  golden__capture strata__corpus__header GOLDEN_ANSWER "$@"
}

# Runs write on a corpus, a document and the document's path.
transcript__corpus_write() {
  golden__capture strata__corpus__write GOLDEN_ANSWER "$@"
}

# Answers the text of a file under a root, as the file has it.
transcript__corpus_file() {
  transcript__bring_fixture "$1"
  if [ ! -f "$1/$2" ]; then
    printf 'no file is at %s\n' "$1/$2" >&2
    GOLDEN_STATUS=1
    return
  fi

  GOLDEN_ANSWER="$(cat "$1/$2")"
}

# Answers the files under a root, one on each line, sorted by their bytes.
transcript__corpus_files() {
  transcript__bring_fixture "$1"
  if [ ! -d "$1" ]; then
    printf 'no directory is at %s\n' "$1" >&2
    GOLDEN_STATUS=1
    return
  fi

  GOLDEN_ANSWER="$(transcript__files_under "$1" | LC_ALL=C sort)"
}

# Prints each file under a directory, as its path from that directory.
transcript__files_under() {
  cd "$1" || return 1
  find . -type f
}

# Runs from_strh on a file under a root.
transcript__corpus_from_strh() {
  transcript__bring_fixture "$1"
  transcript__translate from_strh < "$1/$2"
}

# Copies the directory of a root's name beside the calls file into the
# scratch directory, when there is one and the scratch directory has no
# such root yet.
transcript__bring_fixture() {
  if [ -z "$1" ] || [ -e "$1" ] || [ ! -d "$FIXTURES/$1" ]; then
    return
  fi

  cp -R "$FIXTURES/$1" "$1"
}

# Makes the scratch directory and moves the transcript into it, unless the
# transcript is there already.
transcript__enter_scratch() {
  if [ -n "$SCRATCH" ]; then
    return
  fi

  FIXTURES="$(transcript__whole_path_of "$GOLDEN_CALLS_DIR")"
  STARTED_IN="$PWD"
  SCRATCH="$(mktemp -d "${TMPDIR:-/tmp}/strata-corpus.XXXXXX")"
  cd "$SCRATCH" || exit 1
}

# Prints the whole path of a directory.
transcript__whole_path_of() {
  cd "$1" || return 1
  pwd
}

# Leaves the scratch directory and removes it, when this transcript made
# one.
transcript__drop_scratch() {
  if [ -z "$SCRATCH" ]; then
    return
  fi

  cd "$STARTED_IN" || exit 1
  rm -rf "$SCRATCH"
  SCRATCH=''
}
