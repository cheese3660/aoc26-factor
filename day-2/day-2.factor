! Copyright (C) 2026 Your name.
! See https://factorcode.org/license.txt for BSD license.
USING: kernel sequences assocs math util-aoc prettyprint math.statistics sorting math.order ;
IN: day-2

! Convert a program to its 0->6 representation
: convert-program ( str -- seq ) 
    H{ 
        { 
            CHAR: r
            0
        }
        {
            CHAR: o
            1
        }
        {
            CHAR: y
            2
        }
        {
            CHAR: g
            3
        }
        {
            CHAR: b
            4
        }
        {
            CHAR: v
            5
        }

    }
    swap
    [
        ! map, value
        over
        ! map, value, map
        at
        ! map[value]
    ]
    map
    nip
    ;


! Now we take a value and the target and convert them
: distance ( current target -- next distance )
    ! We have current, target now
    ! We need to put current - target on the stack
    2dup swap -
    ! current target (target - current)
    6 rem
    ! current target distance
    dup 0 =
    ! current target distance =0
    [ drop 6 ] when
    ! current target distance
    nipd
    ! next distance
    ;

: dist-step ( total current target -- new_total next )
    distance
    ! total next distance
    swapd
    ! next total distance
    +
    ! next new_total
    swap
    ;

: sum-distance ( seq -- n )
    0 0
    ! seq total current
    rot
    ! total current seq
    [ dist-step ]
    each
    ! total final
    drop
    ;

: day2-part1 ( str -- n ) convert-program sum-distance ;
: run-day2-part1 ( -- ) 2 day 1 part given as-string day2-part1 . ;

! Now time for part 2

: compare-colors ( color1 color2 -- <=> )
    H{ 
        { 
            CHAR: r
            0
        }
        {
            CHAR: v
            1
        }
        {
            CHAR: b
            2
        }
        {
            CHAR: g
            3
        }
        {
            CHAR: y
            4
        }
        {
            CHAR: o
            5
        }
    }
    ! color1 color2 H
    swap
    ! color1 H color2
    over
    ! color1 H color2 H
    at
    ! color1 H sort2
    -rot
    ! sort2 color1 H
    at
    ! sort2 sort1
    swap
    ! sort1 sort2
    <=>
    ;

: sort-colors ( str -- str ) [ compare-colors ] sort-with ;

: day2-part2 ( str -- n ) sort-colors day2-part1 ;

: run-day2-part2 ( -- ) 2 day 1 part given as-string day2-part2 . ;