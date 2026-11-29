# The names a corpus header is written with (ADR.5@strata), each defined
# once for the programs that read or write a header. A KEY_ value is a key
# as a line writes it, with its quotes. A FEATURE_ value is the name of a
# feature as the fingerprint's uses list it (ADR.14@strata).
# corpus/constants.sh defines the same keys and features for the shell
# verbs, and the two files agree.
#
#   KEY_TOC      ->  "toc", with the quotes
#   FEATURE_TOC  ->  toc

# Fills the KEY_ and FEATURE_ names. A program calls it from BEGIN.
function load_header_names() {
  KEY_FINGERPRINT = "\"fingerprint\""
  KEY_INDEX = "\"index\""
  KEY_TOC = "\"toc\""

  KEY_USES = "\"uses\""
  KEY_CLOSED = "\"closed\""

  KEY_KEY = "\"key\""
  KEY_TAKES = "\"takes\""

  KEY_PATH = "\"path\""
  KEY_LINES = "\"lines\""

  FEATURE_TOC = "toc"
  FEATURE_KEYLESS_LINE = "keyless-line"
}
