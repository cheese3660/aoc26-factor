! Copyright (C) 2026 Your name.
! See https://factorcode.org/license.txt for BSD license.
USING: kernel util-aoc assocs quotations math hashtables.sequences assocs.extras splitting arrays sequences math.parser formatting ;
IN: day-7


! Basically we either store a quot or the actual value in the state
! states is a <sequence-hashtable>
: lookup ( ident state -- x y )
    2dup at ! Get the value at the state
    dup callable? ! check if its a quotation
    [
        ! ident state quotation
        dupd call( state -- x y ) 2array
        ! ident state xy
        [ -rot set-at ] keep
        first2
    ]
    [
        ! ident state value
        2nip first2
    ]
    if
    ;

! We have a few instructions that will be curried together
: is-at         ( state x y -- x y     ) nipd ; ! This one just returns a point
: is-from       ( state dx dy A -- x y ) reach lookup swapd + [ + ] dip nipd ;
: is-between    ( state A B -- x y     ) pick lookup [ swap lookup ] 2dip swapd + 2 / [ + 2 / ] dip ;

! and now we need to do parsing
! seq is already string split, and then it is the 2 tail
: >is-at ( seq -- quot/f )
    dup first "at" sequence=
    [
        second "," split-slice [ string>number ] map first2 [ is-at ] 2curry
    ]
    [
        drop f
    ]
    if
    ;

: >is-between ( seq -- quot/f )
    dup first "between" sequence=
    [
        dup last [ second ] dip [ is-between ] 2curry
    ]
    [
        drop f
    ]
    if
    ;

: >is-from ( seq -- quot/f )
    dup second "from" sequence=
    [
        dup last [ first "," split-slice [ string>number ] map first2 ] dip [ is-from ] 3curry
    ]
    [
        drop f
    ]
    if
    ;

: >instruction ( seq -- quot/f )
    dup >is-at
    [ dup >is-between ] unless*
    [ dup >is-from ] unless*
    nip
    ;

: load-line ( state line -- )
    " " split-slice
    dup first swap 2 tail >instruction
    spin
    set-at
    ;

: load-lines ( seq -- state )
    SH{ } clone
    swap
    [
        dupd load-line
    ]
    each
    ;

: day7-part1 ( seq -- x y ) load-lines "SHOVEL" swap lookup ;

: run-day7-part1 ( -- ) 7 day 1 part given as-strings day7-part1 "%u,%u\n" printf ;