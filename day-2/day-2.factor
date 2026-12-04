! Copyright (C) 2026 Your name.
! See https://factorcode.org/license.txt for BSD license.
USING: kernel sequences assocs math util-aoc prettyprint math.statistics sorting math.order grouping ;
IN: day-2

! Convert a program to its 0->6 representation
: convert-program ( str -- seq ) [ "roygbv" index ] map nip ;

: distance ( current target -- distance ) swap - 1 - 6 rem 1 + ;

: sum-distance ( seq -- n )
    ! Get the distance between pairs starting at 0 and just sum them up
    0 prefix 2 <clumps> [ first2 distance ] [ + ] map-reduce
    ;

: day2-part1 ( str -- n ) convert-program sum-distance ;
: run-day2-part1 ( -- ) 2 day 1 part given as-string day2-part1 . ;

! Now time for part 2

: compare-colors ( color1 color2 -- <=> ) "rvbgyo" index swap "rvbgyo" index swap <=> ;

: sort-colors ( str -- str ) [ compare-colors ] sort-with ;

: day2-part2 ( str -- n ) sort-colors day2-part1 ;

: run-day2-part2 ( -- ) 2 day 1 part given as-string day2-part2 . ;