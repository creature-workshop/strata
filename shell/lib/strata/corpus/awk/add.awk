# A corpus header with a document added to it. strata__corpus__add runs this
# program with silt__run: the document is on stdin, the header is the
# document given with --with, and the path the document gets is the
# argument "path". The program prints the header with three parts longer:
#
# - The index has an entry for every key of the document, and each entry
#   takes every type its key carries (ADR.5@strata, ADR.13@strata).
# - The fingerprint's uses list toc, and keyless-line when the document has
#   a keyless line (ADR.14@strata). A natural primitive is never listed
#   (ADR.39@strata).
# - The toc has the document's entry last: its path and its line count
#   (ADR.10@strata, ADR.28@strata). The entry's place, counted from 1, is the
#   document's number.
#
# Nothing is removed or moved, and every other line of the header is printed
# as it was read. Refused: a header without a fingerprint, an index or a
# toc, a closed header (ADR.8@strata), an index entry that holds anything but
# a key and what it takes, a path the toc already has, a type no natural
# primitive names, and an empty document.
# Loaded after SILT's line library, its translators/strt/index.awk, which
# names the natural primitives, and header_names.awk, which names the
# header's keys and the features.
#
#   0."name":str="build"  added at jobs/2026-09 to a new header
#     ->  the index gains  1.0:map
#                          2."key":str="name"
#                          2."takes":list
#                          3.0:str="str"
#         the toc gains    1.0:map
#                          2."path":str="jobs/2026-09"
#                          2."lines":int=1

# Takes one line of the document: a keyless line is a feature the corpus
# uses, and a map's key goes in the index with the line's type.
function main() {
  parse($0)
  if (!(TYPE in TYPE_CODE)) {
    refuse_line("no natural primitive is named " TYPE)
  }

  if (KEY == "") {
    add_to_uses(FEATURE_KEYLESS_LINE)
  }
  if (is_name(KEY)) {
    index_key(KEY, TYPE)
  }
}

# Sets PATH to the path the caller gave, as the JSON string literal the toc
# writes.
function load_path() {
  PATH = wrap(arg("path"))
}

# Reads the header given with --with into the tables the program prints it
# from,
# and refuses one that lacks a part.
function load_header(__i) {
  read_ahead()

  PARTS = 0
  for (__i = 1; __i <= AHEADS; __i++) {
    parse(AHEAD[__i])
    take_header_line(AHEAD[__i])
  }

  require_part(KEY_FINGERPRINT)
  require_part(KEY_INDEX)
  require_part(KEY_TOC)
}

# Refuses a header that has no part of the name.
function require_part(name) {
  if (!(name in PART_OF)) {
    refuse("not a corpus header: it has no " unwrap(name))
  }
}

# Takes one parsed line of the header: a line at depth 0 opens a part, and
# any other belongs to the part that is open.
function take_header_line(line) {
  if (DEPTH == 0) {
    open_part(line)
  } else if (PARTS == 0) {
    refuse("not a corpus header: " line)
  } else if (PART == KEY_FINGERPRINT) {
    take_fingerprint_line(line)
  } else if (PART == KEY_INDEX) {
    take_index_line(line)
  } else if (PART == KEY_TOC) {
    take_toc_line(line)
  } else {
    keep_line(line)
  }
}

# Opens the part a depth-0 line names.
function open_part(line) {
  PART = KEY
  PARTS++
  PART_NAME[PARTS] = KEY
  PART_LINE[PARTS] = line
  PART_OF[KEY] = PARTS
  KEPT_COUNT[PARTS] = 0
  IN_USES = 0
}

# Keeps a line of a part this program does not change, to print it as read.
function keep_line(line) {
  KEPT[PARTS, ++KEPT_COUNT[PARTS]] = line
}

# Takes a line of the fingerprint. The uses are read into USES, and their
# place among the other lines is remembered. Every other line is kept as
# read. Refuses a closed header.
function take_fingerprint_line(line) {
  if (DEPTH == 1) {
    IN_USES = (KEY == KEY_USES)
  }

  if (IN_USES && DEPTH == 1) {
    HAS_USES = 1
    USES_AFTER = FINGERPRINT_LINES
  } else if (IN_USES) {
    add_to_uses(unwrap(VALUE))
  } else {
    require_open(line)
    FINGERPRINT[++FINGERPRINT_LINES] = line
  }
}

# Refuses the fingerprint line that says the header is closed.
function require_open(line) {
  if (DEPTH == 1 && KEY == KEY_CLOSED && VALUE == "true") {
    refuse("the header is closed, and a document is added to an open one")
  }
}

# Takes a line of the index: an entry's own line starts the next entry, its
# key names it, and each element of its takes is a type the key carries.
function take_index_line(line) {
  if (DEPTH == 1) {
    ENTRIES++
    TAKES_COUNT[ENTRIES] = 0
  } else if (DEPTH == 2 && KEY == KEY_KEY) {
    ENTRY_KEY[ENTRIES] = VALUE
    ENTRY_OF[VALUE] = ENTRIES
  } else if (DEPTH == 3) {
    take_type(ENTRIES, unwrap(VALUE))
  } else if (!(DEPTH == 2 && KEY == KEY_TAKES)) {
    refuse("an index entry holds a key and what it takes, not " line)
  }
}

# Takes a line of the toc, kept as read. An entry's own line is counted,
# and a path equal to the document's is refused.
function take_toc_line(line) {
  TOC[++TOC_LINES] = line
  if (DEPTH == 1) {
    TOC_ENTRIES++
  }
  if (DEPTH == 2 && KEY == KEY_PATH && VALUE == PATH) {
    refuse("the corpus already holds a document at " unwrap(PATH))
  }
}

# Adds a feature's name to the list the program prints as the fingerprint's
# uses, unless the list has it already.
function add_to_uses(name) {
  if (name in USED) {
    return
  }

  USED[name] = 1
  USES[++USES_COUNT] = name
}

# Gives a key an entry in the index, unless it has one, and adds the type
# to what the key takes.
function index_key(key, type) {
  if (!(key in ENTRY_OF)) {
    ENTRIES++
    ENTRY_KEY[ENTRIES] = key
    ENTRY_OF[key] = ENTRIES
    TAKES_COUNT[ENTRIES] = 0
  }

  take_type(ENTRY_OF[key], type)
}

# Adds a type to what an index entry takes, unless the entry lists it.
function take_type(entry, type) {
  if ((entry, type) in TAKEN) {
    return
  }

  TAKEN[entry, type] = 1
  TAKES[entry, ++TAKES_COUNT[entry]] = type
}

# Prints the header, its parts in the order they were read.
function print_header(__part) {
  for (__part = 1; __part <= PARTS; __part++) {
    print PART_LINE[__part]
    print_part(__part)
  }
}

# Prints the lines under one part's own line.
function print_part(part) {
  if (PART_NAME[part] == KEY_FINGERPRINT) {
    print_fingerprint()
  } else if (PART_NAME[part] == KEY_INDEX) {
    print_index()
  } else if (PART_NAME[part] == KEY_TOC) {
    print_toc()
  } else {
    print_kept(part)
  }
}

# Prints the fingerprint's lines as read, with the uses where they stood,
# or last when the header had none.
function print_fingerprint(__i) {
  if (!HAS_USES) {
    USES_AFTER = FINGERPRINT_LINES
  }

  for (__i = 0; __i <= FINGERPRINT_LINES; __i++) {
    if (__i > 0) {
      print FINGERPRINT[__i]
    }
    if (__i == USES_AFTER) {
      print_uses()
    }
  }
}

# Prints the uses: the list's own line, then a str for each feature.
function print_uses(__i) {
  print "1." KEY_USES ":list"
  for (__i = 1; __i <= USES_COUNT; __i++) {
    print "2." (__i - 1) ":str=" wrap(USES[__i])
  }
}

# Prints the index: for each entry its own line, its key, and its takes.
function print_index(__entry) {
  for (__entry = 1; __entry <= ENTRIES; __entry++) {
    print "1." (__entry - 1) ":map"
    print "2." KEY_KEY ":str=" ENTRY_KEY[__entry]
    print "2." KEY_TAKES ":list"
    print_takes(__entry)
  }
}

# Prints the types one index entry takes, a str each.
function print_takes(entry, __i) {
  for (__i = 1; __i <= TAKES_COUNT[entry]; __i++) {
    print "3." (__i - 1) ":str=" wrap(TAKES[entry, __i])
  }
}

# Prints the toc: its lines as read, then the document's entry.
function print_toc(__i) {
  for (__i = 1; __i <= TOC_LINES; __i++) {
    print TOC[__i]
  }

  print "1." TOC_ENTRIES ":map"
  print "2." KEY_PATH ":str=" PATH
  print "2." KEY_LINES ":int=" NR
}

# Prints the lines of a part this program does not change, as read.
function print_kept(part, __i) {
  for (__i = 1; __i <= KEPT_COUNT[part]; __i++) {
    print KEPT[part, __i]
  }
}

BEGIN {
  FINGERPRINT_LINES = 0
  USES_COUNT = 0
  ENTRIES = 0
  TOC_LINES = 0
  TOC_ENTRIES = 0
  HAS_USES = 0

  load_header_names()
  load_types()
  load_path()
  load_header()
}

END {
  if (REFUSED) {
    exit 1
  }
  if (NR == 0) {
    refuse("an empty document holds no value")
  }

  add_to_uses(FEATURE_TOC)
  print_header()
}

{ main() }
