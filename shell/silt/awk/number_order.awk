# How the number on stdin stands to the number sent ahead of it:
# silt__number__gt and the verbs beside it, for a comparison that involves
# a float. Prints -1 when the first is the lesser, 0 when the two are equal
# and 1 when it is the greater. Loaded after lines.awk and
# number_compare.awk.
#
#   0.:float=1.5  with  0.:int=2 sent ahead  ->  -1

# Compares the number on the line with the one read ahead.
function main() {
  parse($0)
  print order_of_numbers(VALUE + 0, SECOND + 0)
}

# Reads the number sent ahead into SECOND.
function load_second() {
  read_ahead()
  parse(AHEAD[1])
  SECOND = VALUE
}

BEGIN {
  load_second()
}

{ main() }
