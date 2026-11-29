# The comparison of two numbers that every program which orders numbers
# uses, so that a sort and a comparison never disagree. This file contains
# functions only.

# Compares two numbers: -1, 0 or 1.
#
#   order_of_numbers(1.5, 2)  ->  -1
function order_of_numbers(a, b) {
  if (a == b) {
    return 0
  }

  return (a < b) ? -1 : 1
}
