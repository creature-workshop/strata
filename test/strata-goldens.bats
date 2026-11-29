#!/usr/bin/env bats
# The corpus verbs (shell/lib/strata/): their golden fixtures, under
# test/fixtures/strata/, run through shell-goldens at shell/.golden in the
# way test/silt-goldens.bats runs SILT's, and the checks on the module's
# shape and names. One fileset is one case, in a directory named
# for it, test/fixtures/strata/<name>/: name.txt is its name and the test's
# name in the log, about.txt explains it and prints when the case fails,
# calls.txt lists the verbs to run, and expected.txt is the transcript
# test/silt-transcript.sh writes.
#
# Every fileset is registered as a test of its own under bash, dash and
# /bin/sh, on SILT's shell tier and again with every walk handed to awk.
# UPDATE_GOLDENS=1 rewrites the expected.txt files from the live answers
# under bash on the shell tier, to be read before they are committed.

bats_require_minimum_version 1.5.0

REPO="$(cd "${BATS_TEST_DIRNAME}/.." && pwd)"
GOLDEN_FIXTURES="$BATS_TEST_DIRNAME/fixtures/strata"

load "${SHELLOPS_DIR:-$REPO/shell/.ops}/test/lib/bats-support/load.bash"
load "${SHELLOPS_DIR:-$REPO/shell/.ops}/test/lib/bats-assert/load.bash"
load "$REPO/shell/.golden/shell/golden/bats.sh"

# The transcript of a fileset's calls under a variant "<tier> tier under
# <shell>": the script run by that shell, with every walk on that tier.
transcript() {
  local tier="${2%% *}" shell="${2##* }"
  SILT_THRESHOLD="$(threshold_of "$tier")" "$shell" "$REPO/test/silt-transcript.sh" "$REPO/shell/silt/api.sh" "$GOLDEN_FIXTURES/$1/calls.txt"
}

# The threshold that puts every walk on a tier: SILT's own for the shell
# tier, 0 for awk.
threshold_of() {
  if [ "$1" = awk ]; then
    printf '0'
  else
    printf '1000000'
  fi
}

@test "shape: no function under shell/lib/strata runs past 60 lines or nests past two levels" {
  run bash "$REPO/test/silt-shape.sh" "$REPO"/shell/lib/strata/*.sh "$REPO"/shell/lib/strata/corpus/*.sh
  echo "$output"
  assert_success
}

@test "names: no function under shell/lib/strata is defined more than once" {
  run bash "$REPO/test/silt-names.sh" "$REPO"/shell/lib/strata/*.sh "$REPO"/shell/lib/strata/corpus/*.sh
  echo "$output"
  assert_success
}

golden__register transcript \
  'shell tier under bash' 'shell tier under dash' 'shell tier under sh' \
  'awk tier under bash' 'awk tier under dash' 'awk tier under sh'
