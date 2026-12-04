! Copyright (C) 2026 Your name.
! See https://factorcode.org/license.txt for BSD license.
USING: tools.test day-1 util-aoc assocs ;
IN: day-1.tests

{ 7 } [ 2 { 3 2 3 2 2 2 2 2 2 } occurences at ] unit-test

{ 186276 } [ 1 day 1 part example as-numbers day1-part1 ] unit-test
{ 193050 } [ 1 day 1 part example as-numbers day1-part2 ] unit-test