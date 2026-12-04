! Copyright (C) 2026 Your name.
! See https://factorcode.org/license.txt for BSD license.
USING: kernel sequences math strings util-aoc prettyprint ;
IN: day-4



: check-insts ( insts code -- valid ) 
    ! Make sure we have over 0 instructions
    over length 0 >
    [
        ! for all ai in code, ai either equals question mark, or insts[i % len insts]

        ! reverse it for short circuiting purposes
        [ 
            ! we have insts element index on the stack
            pick
            ! insts element index insts
            length mod
            ! insts element index'
            ! insts element index'
            pick nth
            ! insts element instruction
            over =
            ! insts element is_same
            [
                ! return false because it does not break the sequence
                drop
                f
            ]
            [
                ! insts element
                CHAR: ?
                = not
                ! return true if it is not equal to ? because then it does break the sequence
            ]
            if
        ] 
        find-index not
        2nip
    ]
    [
        ! insts code here
        2drop
        f
    ]
    if
    ;

: explode-insts ( seq char -- seq )
    dup
    CHAR: ?
    =
    [
        ! Now we need to take every element of the set and map it to every single possible character
        drop
        { "r" "o" "y" "g" "b" "v" }
        swap
        [
            ! all, string
            over
            ! all, string, all
            [
                ! all, string, color
                over prepend
                ! all, string, string'
            ]
            map
            nip
        ]
        map
        concat
        nip
    ]
    [
        ! Now we need to map every element of the set with the given character
        ! seq char
        swap
        ! char seq
        [
            over 1string append
        ]
        map
        nip
    ]
    if
    ;


! Now time for the hardest part
: instructions ( code -- insts )
    dup
    { "" } ! Put the instructions on the stack
    swap
    [
        ! code, set, character
        explode-insts
        ! code, set'
        dup
        [
            ! code, set', insts
            pick
            ! code, set', insts, code
            check-insts
        ]
        find
        nip
        ! code, set' insts or false
    ]
    map-find
    drop
    2nip
    ;



: day4-part1 ( seq -- total ) [ instructions length ] [ + ] map-reduce ;

: run-day4-part1 ( -- ) 4 day 1 part given as-strings day4-part1 . ;

: day4-part2 ( seq -- total ) concat instructions length ;

: run-day4-part2 ( -- ) 4 day 1 part given as-strings day4-part2 . ;