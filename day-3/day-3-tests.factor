! Copyright (C) 2026 Your name.
! See https://factorcode.org/license.txt for BSD license.
USING: tools.test day-3 util-aoc kernel ;
IN: day-3.tests

: day-3-example ( n -- seq ) 3 day 1 part swap example-n as-strings ;
: day-3-example2 ( n -- seq ) 3 day 2 part swap example-n as-strings ;

{ 1 } [ 1 day-3-example day3-part1 ] unit-test
{ 1 } [ 2 day-3-example day3-part1 ] unit-test
{ 1 } [ 3 day-3-example day3-part1 ] unit-test
{ 1 } [ 4 day-3-example day3-part1 ] unit-test
{ 2 } [ 5 day-3-example day3-part1 ] unit-test
{ 2 } [ 6 day-3-example day3-part1 ] unit-test
{ 2 } [ 7 day-3-example day3-part1 ] unit-test
{ 2 } [ 8 day-3-example day3-part1 ] unit-test
{ 5 } [ 9 day-3-example day3-part1 ] unit-test
{ 30 } [ 10 day-3-example day3-part1 ] unit-test

{ 1 } [ 1 day-3-example2 day3-part2 ] unit-test
{ 1 } [ 2 day-3-example2 day3-part2 ] unit-test
{ 1 } [ 3 day-3-example2 day3-part2 ] unit-test
{ 1 } [ 4 day-3-example2 day3-part2 ] unit-test
{ 6 } [ 5 day-3-example2 day3-part2 ] unit-test
{ 6 } [ 6 day-3-example2 day3-part2 ] unit-test
{ 5 } [ 7 day-3-example2 day3-part2 ] unit-test
{ 196 } [ 8 day-3-example2 day3-part2 ] unit-test