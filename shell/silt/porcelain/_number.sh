#!/usr/bin/env bash

: <<'FRAGMENT'
The `@` names in shell/silt/plumbing/number.sh: @number__gt, @number__lt,
@number__eq, @number__ne, @number__gte, @number__lte, @is_zero,
@is_positive, @is_negative, @is_number, @is_integer and @is_nan.
FRAGMENT

: <<'PUB_FUN'
Answers true when the first number is greater than the second, and false
otherwise. A number is a SILT document that is one int or one float. Two
ints are compared exactly, whatever their length. An int and a float, or
two floats, are compared as IEEE binary64.

Refuses a document that is not one number, and a float that is inf, -inf
or nan.

  @number__gt more '0.:int=3' '0.:int=2'       ->  more=true
  @number__gt more '0.:int=2' '0.:float=2.5'   ->  more=false

  The same, with each SILT document written as JSON:

    @number__gt more 3 2     ->  more=true
    @number__gt more 2 2.5   ->  more=false

  @number__gt more '0.:str="3"' '0.:int=2'
    ->  refused: a number is one int or one float, not '0.:str="3"'

args:
  $1  The name of the variable to answer in
  $2  The first number, a SILT document
  $3  The second number, a SILT document
PUB_FUN
@number__gt() {
  silt__number__gt "$@"
}

: <<'PUB_FUN'
Answers true when the first number is less than the second, and false
otherwise. It reads and refuses what @number__gt does.

  @number__lt less '0.:int=2' '0.:int=3'   ->  less=true

  The same, with each SILT document written as JSON:

    @number__lt less 2 3   ->  less=true

args:
  $1  The name of the variable to answer in
  $2  The first number, a SILT document
  $3  The second number, a SILT document
PUB_FUN
@number__lt() {
  silt__number__lt "$@"
}

: <<'PUB_FUN'
Answers true when the two numbers are equal, and false otherwise. An int
and a float that have the same value are equal, which @equals does not
say of them. It reads and refuses what @number__gt does.

  @number__eq same '0.:int=2' '0.:float=2.0'   ->  same=true

  The same, with each SILT document written as JSON:

    @number__eq same 2 2.0   ->  same=true

args:
  $1  The name of the variable to answer in
  $2  The first number, a SILT document
  $3  The second number, a SILT document
PUB_FUN
@number__eq() {
  silt__number__eq "$@"
}

: <<'PUB_FUN'
Answers true when the two numbers are not equal, and false otherwise. It
is the opposite of @number__eq, so an int and a float that have the same
value are not unequal. It reads and refuses what @number__gt does.

  @number__ne differ '0.:int=2' '0.:int=3'       ->  differ=true
  @number__ne differ '0.:int=2' '0.:float=2.0'   ->  differ=false

  The same, with each SILT document written as JSON:

    @number__ne differ 2 3     ->  differ=true
    @number__ne differ 2 2.0   ->  differ=false

args:
  $1  The name of the variable to answer in
  $2  The first number, a SILT document
  $3  The second number, a SILT document
PUB_FUN
@number__ne() {
  silt__number__ne "$@"
}

: <<'PUB_FUN'
Answers true when the first number is greater than the second or equal to
it, and false otherwise. It reads and refuses what @number__gt does.

  @number__gte enough '0.:int=3' '0.:int=3'   ->  enough=true

  The same, with each SILT document written as JSON:

    @number__gte enough 3 3   ->  enough=true

args:
  $1  The name of the variable to answer in
  $2  The first number, a SILT document
  $3  The second number, a SILT document
PUB_FUN
@number__gte() {
  silt__number__gte "$@"
}

: <<'PUB_FUN'
Answers true when the first number is less than the second or equal to it,
and false otherwise. It reads and refuses what @number__gt does.

  @number__lte within '0.:int=3' '0.:int=4'   ->  within=true

  The same, with each SILT document written as JSON:

    @number__lte within 3 4   ->  within=true

args:
  $1  The name of the variable to answer in
  $2  The first number, a SILT document
  $3  The second number, a SILT document
PUB_FUN
@number__lte() {
  silt__number__lte "$@"
}

: <<'PUB_FUN'
Answers true when the SILT document is a number equal to zero, and false
for any other document. The int 0, the int -0 and the float 0.0 are zero.
A str that spells a zero, a bool, a map and a float that is nan are not.
It refuses nothing.

  @is_zero none '0.:int=0'       ->  none=true
  @is_zero none '0.:float=0.0'   ->  none=true
  @is_zero none '0.:int=3'       ->  none=false
  @is_zero none '0.:str="0"'     ->  none=false

  The same, with each SILT document written as JSON:

    @is_zero none 0     ->  none=true
    @is_zero none 0.0   ->  none=true
    @is_zero none 3     ->  none=false
    @is_zero none "0"   ->  none=false

args:
  $1  The name of the variable to answer in
  $2  The SILT document
PUB_FUN
@is_zero() {
  silt__is_zero "$@"
}

: <<'PUB_FUN'
Answers true when the SILT document is a number above zero, and false for
any other document, one that is not a number among them. inf is above
zero, and nan is not. It refuses nothing.

  @is_positive above '0.:int=3'       ->  above=true
  @is_positive above '0.:int=0'       ->  above=false
  @is_positive above '0.:str="3"'     ->  above=false

  The same, with each SILT document written as JSON:

    @is_positive above 3     ->  above=true
    @is_positive above 0     ->  above=false
    @is_positive above "3"   ->  above=false

args:
  $1  The name of the variable to answer in
  $2  The SILT document
PUB_FUN
@is_positive() {
  silt__is_positive "$@"
}

: <<'PUB_FUN'
Answers true when the SILT document is a number below zero, and false for
any other document, one that is not a number among them. -0 is zero, and
is not below it. -inf is below zero, and nan is not. It refuses nothing.

  @is_negative below '0.:float=-0.5'   ->  below=true
  @is_negative below '0.:int=-0'       ->  below=false

  The same, with each SILT document written as JSON:

    @is_negative below -0.5   ->  below=true
    @is_negative below -0     ->  below=false

args:
  $1  The name of the variable to answer in
  $2  The SILT document
PUB_FUN
@is_negative() {
  silt__is_negative "$@"
}

: <<'PUB_FUN'
Answers true when the SILT document is one number, an int or a float, and
false for any other document. inf, -inf and nan are floats, so they are
numbers here. It refuses nothing.

  @is_number yes '0.:int=3'       ->  yes=true
  @is_number yes '0.:float=2.5'   ->  yes=true
  @is_number yes '0.:str="3"'     ->  yes=false

  The same, with each SILT document written as JSON:

    @is_number yes 3     ->  yes=true
    @is_number yes 2.5   ->  yes=true
    @is_number yes "3"   ->  yes=false

args:
  $1  The name of the variable to answer in
  $2  The SILT document
PUB_FUN
@is_number() {
  silt__is_number "$@"
}

: <<'PUB_FUN'
Answers true when the SILT document is one int, and false for any other
document. A float is not an int, whatever its value: 2.0 is a float. It
refuses nothing.

  @is_integer whole '0.:int=3'       ->  whole=true
  @is_integer whole '0.:float=2.0'   ->  whole=false

  The same, with each SILT document written as JSON:

    @is_integer whole 3     ->  whole=true
    @is_integer whole 2.0   ->  whole=false

args:
  $1  The name of the variable to answer in
  $2  The SILT document
PUB_FUN
@is_integer() {
  silt__is_integer "$@"
}

: <<'PUB_FUN'
Answers true when the SILT document is the float nan, and false for any
other document. It refuses nothing.

  @is_nan lost '0.:float=nan'   ->  lost=true
  @is_nan lost '0.:float=2.5'   ->  lost=false

args:
  $1  The name of the variable to answer in
  $2  The SILT document
PUB_FUN
@is_nan() {
  silt__is_nan "$@"
}
