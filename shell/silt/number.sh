#!/bin/sh

: <<'MODULE'
silt__number__gt, silt__number__lt, silt__number__eq, silt__number__ne,
silt__number__gte and silt__number__lte: how one number compares with
another. silt__is_zero, silt__is_positive and silt__is_negative: where a
document is from zero, when it is a number. silt__is_number,
silt__is_integer and silt__is_nan: what kind of number a document is.

A number is a scalar document that is an int or a float (ADR.3@strata). Two
ints are compared exactly in the shell, whatever their length. A comparison
with a float goes to awk, which compares the two as IEEE binary64, so an
int too long for a binary64 loses digits there. A comparison refuses a
document that is not a number, and inf, -inf and nan. The is_ verbs refuse
nothing: each answers false for a document that is not what it asks about.
To them inf is above zero, -inf is below it, and nan is neither.
MODULE

# CONST: How the first of two numbers stands to the second when it is the lesser.
__silt__number__LESS='less'

# CONST: How the first of two numbers stands to the second when they are equal.
__silt__number__EQUAL='equal'

# CONST: How the first of two numbers stands to the second when it is the greater.
__silt__number__GREATER='greater'

# CONST: The name of the type an int has (ADR.3@strata).
__silt__number__INT='int'

# CONST: The name of the type a float has (ADR.3@strata).
__silt__number__FLOAT='float'

# CONST: The float that is not a number, as a document.
__silt__number__NAN='0.:float=nan'

# CONST: The float above every number, as a document.
__silt__number__INFINITY='0.:float=inf'

# CONST: The float below every number, as a document.
__silt__number__NEGATIVE_INFINITY='0.:float=-inf'

# CONST: The number that is_zero, is_positive and is_negative compare with.
__silt__number__ZERO='0.:int=0'

# CONST: The most characters an int may have for the shell's own arithmetic to compare it.
__silt__number__SHELL_DIGITS=18

# CONST: A pattern that matches that many characters, for cutting a long int into pieces.
__silt__number__PIECE='??????????????????'

: <<'PUB_FUN'
The plumbing of @number__gt: the same arguments in the same order, and the
same answer. shell/silt/porcelain/_number.sh documents it.
PUB_FUN
silt__number__gt() {
  __silt__number__answer "${1:-}" "${2:-}" "${3:-}" "$__silt__number__GREATER"
}

: <<'PUB_FUN'
The plumbing of @number__lt: the same arguments in the same order, and the
same answer. shell/silt/porcelain/_number.sh documents it.
PUB_FUN
silt__number__lt() {
  __silt__number__answer "${1:-}" "${2:-}" "${3:-}" "$__silt__number__LESS"
}

: <<'PUB_FUN'
The plumbing of @number__eq: the same arguments in the same order, and the
same answer. shell/silt/porcelain/_number.sh documents it.
PUB_FUN
silt__number__eq() {
  __silt__number__answer "${1:-}" "${2:-}" "${3:-}" "$__silt__number__EQUAL"
}

: <<'PUB_FUN'
The plumbing of @number__ne: the same arguments in the same order, and the
same answer. shell/silt/porcelain/_number.sh documents it.
PUB_FUN
silt__number__ne() {
  __silt__number__answer "${1:-}" "${2:-}" "${3:-}" "$__silt__number__LESS" "$__silt__number__GREATER"
}

: <<'PUB_FUN'
The plumbing of @number__gte: the same arguments in the same order, and the
same answer. shell/silt/porcelain/_number.sh documents it.
PUB_FUN
silt__number__gte() {
  __silt__number__answer "${1:-}" "${2:-}" "${3:-}" "$__silt__number__GREATER" "$__silt__number__EQUAL"
}

: <<'PUB_FUN'
The plumbing of @number__lte: the same arguments in the same order, and the
same answer. shell/silt/porcelain/_number.sh documents it.
PUB_FUN
silt__number__lte() {
  __silt__number__answer "${1:-}" "${2:-}" "${3:-}" "$__silt__number__LESS" "$__silt__number__EQUAL"
}

: <<'PUB_FUN'
The plumbing of @is_zero: the same arguments in the same order, and the
same answer. shell/silt/porcelain/_number.sh documents it.
PUB_FUN
silt__is_zero() {
  __silt__number__answer_from_zero "${1:-}" "${2:-}" "$__silt__number__EQUAL"
}

: <<'PUB_FUN'
The plumbing of @is_positive: the same arguments in the same order, and the
same answer. shell/silt/porcelain/_number.sh documents it.
PUB_FUN
silt__is_positive() {
  __silt__number__answer_from_zero "${1:-}" "${2:-}" "$__silt__number__GREATER"
}

: <<'PUB_FUN'
The plumbing of @is_negative: the same arguments in the same order, and the
same answer. shell/silt/porcelain/_number.sh documents it.
PUB_FUN
silt__is_negative() {
  __silt__number__answer_from_zero "${1:-}" "${2:-}" "$__silt__number__LESS"
}

: <<'PUB_FUN'
The plumbing of @is_number: the same arguments in the same order, and the
same answer. shell/silt/porcelain/_number.sh documents it.
PUB_FUN
silt__is_number() {
  __silt__number__answer_kind "${1:-}" "${2:-}" "$__silt__number__INT" "$__silt__number__FLOAT"
}

: <<'PUB_FUN'
The plumbing of @is_integer: the same arguments in the same order, and the
same answer. shell/silt/porcelain/_number.sh documents it.
PUB_FUN
silt__is_integer() {
  __silt__number__answer_kind "${1:-}" "${2:-}" "$__silt__number__INT"
}

: <<'PUB_FUN'
The plumbing of @is_nan: the same arguments in the same order, and the same
answer. shell/silt/porcelain/_number.sh documents it.
PUB_FUN
silt__is_nan() {
  __silt__out "${1:-}" || return 1
  __silt__is_spelled "${2:-}" "$__silt__number__NAN"
  __silt__answer
}

: <<'FUN'
Answers true in the caller's variable when the document is one number of a
kind wanted, and false for any other document.

args:
  $1  The name of the variable to answer in
  $2  The document
  $3  A kind that makes the answer true, int or float
  $4  Another such kind, when there is one
FUN
__silt__number__answer_kind() {
  __silt__out "$1" || return 1

  __silt__number__kind "$2"
  __silt__ANSWER=false
  if [ -n "$__silt__number__KIND" ]; then
    __silt__number__kind_matches "$3" "${4:-}"
  fi

  __silt__answer
}

: <<'FUN'
Sets __silt__ANSWER to true when __silt__number__KIND is one of the kinds
given, and to false otherwise.

args:
  $1  A kind that makes the answer true
  $2  Another such kind, or nothing
FUN
__silt__number__kind_matches() {
  __silt__ANSWER=false
  if [ "$__silt__number__KIND" = "$1" ] || [ "$__silt__number__KIND" = "$2" ]; then
    __silt__ANSWER=true
  fi
}

: <<'FUN'
Sets __silt__number__KIND to int when the document is one int, to float
when it is one float, and to nothing for any other document. It reports
nothing.

  __silt__number__kind '0.:int=7'       ->  KIND=int
  __silt__number__kind '0.:float=nan'   ->  KIND=float
  __silt__number__kind '0.:str="7"'     ->  KIND=

args:
  $1  The document
FUN
__silt__number__kind() {
  __silt__number__KIND=''

  case "$1" in
    *"$__silt__NL"*) ;;
    0.:int=*) __silt__number__KIND="$__silt__number__INT" ;;
    0.:float=*) __silt__number__KIND="$__silt__number__FLOAT" ;;
  esac
}

: <<'FUN'
Answers true in the caller's variable when the document is a number that
stands to zero in the way wanted, and false for any other document.

args:
  $1  The name of the variable to answer in
  $2  The document
  $3  The way that makes the answer true
FUN
__silt__number__answer_from_zero() {
  __silt__out "$1" || return 1
  __silt__number__answer_from_zero__out="$__silt__OUT"

  __silt__number__from_zero "$2" || return 1
  __silt__number__matches "$3"

  __silt__OUT="$__silt__number__answer_from_zero__out"
  __silt__answer
}

: <<'FUN'
Sets __silt__number__ORDER to how the document stands to zero, and to
nothing when it has no place there: a document that is not a number, and
nan. inf is above zero and -inf is below it.

  __silt__number__from_zero '0.:int=-7'      ->  ORDER less
  __silt__number__from_zero '0.:float=inf'   ->  ORDER greater
  __silt__number__from_zero '0.:float=nan'   ->  ORDER empty

args:
  $1  The document
FUN
__silt__number__from_zero() {
  __silt__number__ORDER=''

  case "$1" in
    "$__silt__number__INFINITY") __silt__number__ORDER="$__silt__number__GREATER" ;;
    "$__silt__number__NEGATIVE_INFINITY") __silt__number__ORDER="$__silt__number__LESS" ;;
    *) __silt__number__finite_from_zero "$1" ;;
  esac
}

: <<'FUN'
Sets __silt__number__ORDER to how a finite number stands to zero, and
leaves it as it is for any other document.

args:
  $1  The document
FUN
__silt__number__finite_from_zero() {
  __silt__number__is_finite "$1"
  if [ "$__silt__number__IS_FINITE" = true ]; then
    __silt__number__order "$1" "$__silt__number__ZERO"
  fi
}

: <<'FUN'
Sets __silt__number__IS_FINITE to true when the document is one int or one
float that is not inf, -inf or nan, and to false otherwise. It reports
nothing.

  __silt__number__is_finite '0.:int=7'       ->  IS_FINITE=true
  __silt__number__is_finite '0.:str="7"'     ->  IS_FINITE=false
  __silt__number__is_finite '0.:float=nan'   ->  IS_FINITE=false

args:
  $1  The document
FUN
__silt__number__is_finite() {
  __silt__number__IS_FINITE=false

  __silt__number__kind "$1"
  if [ -z "$__silt__number__KIND" ]; then
    return 0
  fi

  case "$1" in
    "$__silt__number__NAN" | "$__silt__number__INFINITY" | "$__silt__number__NEGATIVE_INFINITY") ;;
    *) __silt__number__IS_FINITE=true ;;
  esac
}

: <<'FUN'
Sets __silt__ANSWER to true when __silt__number__ORDER is one of the ways
given, and to false otherwise, also when no order was found.

args:
  $1  A way that makes the answer true
  $2  Another such way, when there is one
FUN
__silt__number__matches() {
  __silt__ANSWER=false
  if [ -z "$__silt__number__ORDER" ]; then
    return 0
  fi

  if [ "$__silt__number__ORDER" = "$1" ] || [ "$__silt__number__ORDER" = "${2:-}" ]; then
    __silt__ANSWER=true
  fi
}

: <<'FUN'
Answers true in the caller's variable when the first number stands to the
second in one of the ways wanted, and false otherwise.

registers:
  __silt__number__ORDER  How the first number stands to the second

args:
  $1  The name of the variable to answer in
  $2  The first number
  $3  The second number
  $4  A way that makes the answer true
  $5  Another such way, when there is one
FUN
__silt__number__answer() {
  __silt__out "$1" || return 1
  __silt__number__answer__out="$__silt__OUT"

  __silt__number__order "$2" "$3" || return 1
  __silt__number__matches "$4" "${5:-}"

  __silt__OUT="$__silt__number__answer__out"
  __silt__answer
}

: <<'FUN'
Sets __silt__number__ORDER to how the first number stands to the second.
Refuses a document that is not one finite number.

args:
  $1  The first number
  $2  The second number
FUN
__silt__number__order() {
  __silt__number__read "$1" || return 1
  __silt__number__order__type="$__silt__TYPE"
  __silt__number__order__value="$__silt__VALUE"
  __silt__number__read "$2" || return 1

  if [ "$__silt__number__order__type" = "$__silt__number__INT" ] && [ "$__silt__TYPE" = "$__silt__number__INT" ]; then
    __silt__number__order_ints "$__silt__number__order__value" "$__silt__VALUE"
  else
    __silt__number__order_in_awk "$1" "$2"
  fi
}

: <<'FUN'
Reads a number into __silt__TYPE and __silt__VALUE. Refuses an empty
document, one of more than one line, a line that is not a scalar, a type that is not int or
float, and a float that is inf, -inf or nan.

  __silt__number__read '0.:int=7'       ->  TYPE int  VALUE 7
  __silt__number__read '0.:str="7"'     ->  fails
  __silt__number__read '0.:float=nan'   ->  fails

args:
  $1  The document
FUN
__silt__number__read() {
  case "$1" in
    # structs-lint: allow -- whether a document is empty or has a second line; SILT sits beneath structs
    '' | *"$__silt__NL"*)
      __silt__number__refuse "$1"
      return 1
      ;;
  esac

  __silt__parse "$1" || return 1
  if [ "$__silt__DEPTH" != 0 ] || [ -n "$__silt__KEY" ]; then
    __silt__number__refuse "$1"
    return 1
  fi

  __silt__number__require_finite "$1"
}

: <<'FUN'
Refuses the line last parsed unless it is an int, or a float that is not
inf, -inf or nan.

args:
  $1  The document, for the message
FUN
__silt__number__require_finite() {
  case "$__silt__TYPE=$__silt__VALUE" in
    float=inf | float=-inf | float=nan)
      __silt__fail "a comparison takes a finite number, not $__silt__VALUE"
      return 1
      ;;
    int=* | float=*) ;;
    *)
      __silt__number__refuse "$1"
      return 1
      ;;
  esac
}

: <<'FUN'
Reports a document that is not a number, and returns 1.

args:
  $1  The document
FUN
__silt__number__refuse() {
  __silt__fail "a number is one int or one float, not '$1'"
}

: <<'FUN'
Sets __silt__number__ORDER for two ints, exactly. Two ints short enough for
the shell's arithmetic are compared by it. A longer one is compared by its
sign and then by its digits.

  __silt__number__order_ints 3 12                                           ->  ORDER less
  __silt__number__order_ints 99999999999999999999 99999999999999999998     ->  ORDER greater

args:
  $1  The first int, as a line writes it
  $2  The second int, as a line writes it
FUN
__silt__number__order_ints() {
  if [ "${#1}" -le "$__silt__number__SHELL_DIGITS" ] && [ "${#2}" -le "$__silt__number__SHELL_DIGITS" ]; then
    __silt__number__order_short "$1" "$2"
  else
    __silt__number__order_long "$1" "$2"
  fi
}

: <<'FUN'
Sets __silt__number__ORDER for two ints the shell's arithmetic can read.
Digits with zeros in front are read as a decimal number.

args:
  $1  The first int
  $2  The second int
FUN
__silt__number__order_short() {
  if [ "$1" -lt "$2" ]; then
    __silt__number__ORDER="$__silt__number__LESS"
  elif [ "$1" -gt "$2" ]; then
    __silt__number__ORDER="$__silt__number__GREATER"
  else
    __silt__number__ORDER="$__silt__number__EQUAL"
  fi
}

: <<'FUN'
Sets __silt__number__ORDER for two ints of which one is too long for the
shell's arithmetic. A negative int is less than one that is not. Two of
the same sign are ordered by their digits, the other way round when both
are negative.

args:
  $1  The first int
  $2  The second int
FUN
__silt__number__order_long() {
  __silt__number__split "$1"
  __silt__number__order_long__negative="$__silt__number__NEGATIVE"
  __silt__number__order_long__digits="$__silt__number__DIGITS"
  __silt__number__split "$2"

  if [ "$__silt__number__order_long__negative" != "$__silt__number__NEGATIVE" ]; then
    __silt__number__order_by_sign "$__silt__number__order_long__negative"
    return 0
  fi

  __silt__number__order_digits "$__silt__number__order_long__digits" "$__silt__number__DIGITS"
  if [ "$__silt__number__NEGATIVE" = true ]; then
    __silt__number__reverse
  fi
}

: <<'FUN'
Splits an int into __silt__number__NEGATIVE, true when it is below zero,
and __silt__number__DIGITS, its digits without the sign. -0 is zero, and
is not negative.

  __silt__number__split -12   ->  NEGATIVE true   DIGITS 12
  __silt__number__split -0    ->  NEGATIVE false  DIGITS 0

args:
  $1  The int
FUN
__silt__number__split() {
  __silt__number__DIGITS="${1#-}"

  if [ "$__silt__number__DIGITS" = "$1" ] || [ "$__silt__number__DIGITS" = 0 ]; then
    __silt__number__NEGATIVE=false
  else
    __silt__number__NEGATIVE=true
  fi
}

: <<'FUN'
Sets __silt__number__ORDER for two ints of different signs: the negative
one is the lesser.

args:
  $1  Whether the first int is negative, true or false
FUN
__silt__number__order_by_sign() {
  if [ "$1" = true ]; then
    __silt__number__ORDER="$__silt__number__LESS"
  else
    __silt__number__ORDER="$__silt__number__GREATER"
  fi
}

: <<'FUN'
Turns __silt__number__ORDER round: less becomes greater, greater becomes
less, and equal stays.
FUN
__silt__number__reverse() {
  if [ "$__silt__number__ORDER" = "$__silt__number__LESS" ]; then
    __silt__number__ORDER="$__silt__number__GREATER"
  elif [ "$__silt__number__ORDER" = "$__silt__number__GREATER" ]; then
    __silt__number__ORDER="$__silt__number__LESS"
  fi
}

: <<'FUN'
Sets __silt__number__ORDER for two runs of digits with no zero in front.
The longer run is the greater. Two of one length are compared a piece at a
time from the front, each piece short enough for the shell's arithmetic,
until two pieces differ.

  __silt__number__order_digits 100 99   ->  ORDER greater

args:
  $1  The first run of digits
  $2  The second run of digits
FUN
__silt__number__order_digits() {
  if [ "${#1}" -ne "${#2}" ]; then
    __silt__number__order_short "${#1}" "${#2}"
    return 0
  fi

  __silt__number__order_digits__first="$1"
  __silt__number__order_digits__second="$2"
  __silt__number__ORDER="$__silt__number__EQUAL"

  while [ -n "$__silt__number__order_digits__first" ] && [ "$__silt__number__ORDER" = "$__silt__number__EQUAL" ]; do
    __silt__number__cut "$__silt__number__order_digits__first"
    __silt__number__order_digits__piece="$__silt__number__HEAD"
    __silt__number__order_digits__first="$__silt__number__REST"
    __silt__number__cut "$__silt__number__order_digits__second"
    __silt__number__order_digits__second="$__silt__number__REST"

    __silt__number__order_short "$__silt__number__order_digits__piece" "$__silt__number__HEAD"
  done
}

: <<'FUN'
Cuts a run of digits into __silt__number__HEAD, its first piece, and
__silt__number__REST, what follows. A run no longer than a piece is its
own head, and leaves no rest.

  __silt__number__cut 1234567890123456789012   ->  HEAD 123456789012345678  REST 9012

args:
  $1  The run of digits
FUN
__silt__number__cut() {
  if [ "${#1}" -le "$__silt__number__SHELL_DIGITS" ]; then
    __silt__number__HEAD="$1"
    __silt__number__REST=''
    return 0
  fi

  # shellcheck disable=SC2295  # the piece is a pattern, and matches as one on purpose
  __silt__number__REST="${1#$__silt__number__PIECE}"
  __silt__number__HEAD="${1%"$__silt__number__REST"}"
}

: <<'FUN'
Sets __silt__number__ORDER for two numbers of which one is a float, by
asking awk, which answers -1, 0 or 1 as its order_of_numbers does.

args:
  $1  The first number
  $2  The second number
FUN
__silt__number__order_in_awk() {
  __silt__hand_off_with "$1" "$2" 'number_compare number_order' || return 1

  case "$__silt__ANSWER" in
    -1) __silt__number__ORDER="$__silt__number__LESS" ;;
    0) __silt__number__ORDER="$__silt__number__EQUAL" ;;
    1) __silt__number__ORDER="$__silt__number__GREATER" ;;
    *)
      __silt__fail "the comparison answered '$__silt__ANSWER', which is no order"
      return 1
      ;;
  esac
}
