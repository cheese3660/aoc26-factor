! Copyright (C) 2026 Your name.
! See https://factorcode.org/license.txt for BSD license.
USING: kernel sequences math strings util-aoc prettyprint math.order ranges ;
IN: day-4


: combine-characters ( tail-char pre-char -- char/f )
    over CHAR: ? =
    [
        ! tail prefix
        nip
        ! always just return the prefix here
    ]
    [
        dup CHAR: ? =
        [
            drop
            ! Always just return the tail character here
        ]
        [
            ! tail pre
            over =
            [
                ! tail
            ]
            [
                ! tail
                drop f
            ]
            if
        ]
        if
    ]
    if
    ;

: matches-tail? ( tail-slice prefix-slice -- t/f )
    ! We want to check the minimum of either the tail length or prefix-slice length
    ! This actually updates the prefix-slice as it goes as well (when we encounter non-? into ?)
    over length
    ! tail-slice prefix-slice tail-length
    over length
    ! tail-slice prefix-slice tail-length prefix-length
    min
    ! tail-slice prefix-slice iteration length
    [0..b)
    ! tail-slice prefix-slice indices
    [
        ! tail-slice prefix-slice index
        ! so now we need the nth prefix character and the nth tail-slice character
        dup pick nth
        ! tail-slice prefix-slice index pre-char
        [ dup reach nth ] dip
        ! tail-slice prefix-slice index tail-char pre-char
        combine-characters
        [
            ! tail-slice prefix-slice index new-prefix-char
            ! We want tail-slice new-prefix-char index prefix-slice [ drop ]
            swap
            ! tail-slice prefix-slice new-prefix-char index
            pick
            ! tail-slice prefix-slice new-prefix-char index prefix-slice
            [ drop ]
            change-nth
            ! tail-slice prefix-slice
            t
        ]
        [
            ! tail-slice prefix-slice index
            ! Characters cannot match, therefore we are unable to do anything here
            drop f
        ]
        if*
    ]
    all?
    2nip
    ;


: periodic? ( tail-slice prefix-slice -- flag )
    ! Here we first check if the prefix matches the tail
    2dup matches-tail?
    ! Then we do stuff recursively if so, otherwise we break
    [
        ! tail-slice prefix-slice
        over length
        0 =
        [
            ! Length = 0 here, other base case for true
            ! tail-slice prefix-slice
            2drop
            t
        ]
        [

            ! tail-slice prefix-slice
            dup length
            ! tail-slice prefix-slice prefix-length
            swapd
            ! prefix-slice tail-slice prefix-length
            index-or-length
            tail-slice
            ! prefix-slice new-tail-slice
            swap
            periodic?
        ]
        if
    ]
    [
        ! base case for false, we have tail-slice prefix-slice here
        2drop
        f
    ]
    if
    ;



: valid-subset? ( length code-slice -- is-valid ) 
    ! What we eventually want on the stack before is-periodic: tail-slice prefix-slice
    dup
    ! length code-slice code-slice
    pick
    ! length code-slice prefix-slice length
    head
    ! length code-slice prefix
    0 tail-slice
    ! length code-slice prefix-slice
    nipd
    ! code-slice prefix-slice
    periodic?
;

! New O(n^2) algorithm, we don't need the exact algorithm
: num-instructions ( code -- count )
    0 tail-slice
    dup
    length
    [1..b]
    [
        ! code-slice subset-length
        over valid-subset?
    ]
    find
    ! code elem, index
    2nip
    ;

: day4-part1 ( seq -- total ) [ num-instructions ] [ + ] map-reduce ;

: run-day4-part1 ( -- ) 4 day 1 part given as-strings day4-part1 . ;

: day4-part2 ( seq -- total ) concat num-instructions ;

: run-day4-part2 ( -- ) 4 day 1 part given as-strings day4-part2 . ;