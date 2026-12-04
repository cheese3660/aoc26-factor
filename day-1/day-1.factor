! Copyright (C) 2026 Your name.
! See https://factorcode.org/license.txt for BSD license.
USING: assocs kernel sequences sorting math util-aoc prettyprint ;
IN: day-1


! Given a sequence for part 1, what we need to do is find the 3 most common numbers and multiply them together

! So let's start by defining something that takes a list and counts the occurences

: occurences ( seq -- assoc ) 
    H{ } clone ! Create an empty hash set
    swap
    [
        ! Coming in on the stack we have
        ! Value at the bottom, and then the hash set above it
        ! i.e. assoc value
        1
        ! assoc value 1
        swap
        ! assoc 1 value
        ! need assoc cloned
        pick
        ! assoc 1 value assoc
        at+
    ] 
    ! assoc seq fn
    each
    ;

! Apparently the above already exists in math: histogram ( seq -- hashtable )

! Then we need to sort the values, that has that 

: sorted-occurences ( seq -- seq ) occurences sort-values ;

: day1-part1 ( seq -- n ) sorted-occurences 3 tail* 1 [ first * ] reduce ;

: run-day1-part1 ( -- ) 1 day 1 part given as-numbers day1-part1 . ;

: day1-part2 ( seq -- n ) sorted-occurences 3 head 1 [ first * ] reduce ;

: run-day1-part2 ( -- ) 1 day 1 part given as-numbers day1-part2 . ;

: run-day1 ( -- ) run-day1-part1 run-day1-part2 ; 