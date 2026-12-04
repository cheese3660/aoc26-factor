! Copyright (C) 2026 Your name.
! See https://factorcode.org/license.txt for BSD license.
USING: kernel sequences math math.order ranges prettyprint util-aoc ;
IN: day-3

CONSTANT: grid-tree CHAR: #

! We are going to have a lot of information in this bottom function
! As it ends up basically being a huge check

: is-tree ( grid row column -- tree )
        ! We actually want column row grid here
        ! x y z -> z y x
        spin
        ! column row grid
        ?nth
        [
            ! column row'
            ?nth
            ! value or f
            grid-tree
            =
        ]
        [
            ! column
            drop
            f
        ]
        if*
    ;

:: is-square ( grid row column size -- square )
    grid row size + column is-tree
    [ grid row column size + is-tree ] [ f ] if
    [ grid row size + column size + is-tree ] [ f ] if
    ;

! Lets see if we can do it with named values
: check-tile ( grid row column -- squares )
    ! We need to keep the grid here, so we need grid row column 
    over
    ! grid row column row
    reach
    ! grid row column row grid
    nth
    ! grid row column row'
    dupd
    ! grid row column column row'
    nth
    ! grid row column tile
    grid-tree =
    ! grid row column is-tree
    [
        ! Tree
        ! So now the scan count, so we want the minimum of (width - column)-1 & (height - column)-1
        ! grid row column
        pick length pick - 1 -
        ! grid row column rem_height
        reach 0 swap nth length
        ! grid row column rem_height width
        pick - 1 -
        ! grid row column rem_height rem_width
        min dup 0 >
        [
            ! grid row column scan_count
            [1..b] 
            ! grid row column to_scan
            [ 
                ! grid row column size <- just need this duplicated...
                4dup is-square
                ! grid row column size square
                nip
            ] filter length
            ! grid row column size length
            3nip
        ]
        [
            ! grid row column 0
            4drop
            0
        ]
        if
    ]
    [
        ! No tree
        3drop
        0
    ]
    if
    ;

! So now that we can check each individual tile, we just need to do it per row
: check-row ( grid row -- squares )
    over dupd nth length 
    [0..b)
    [ 3dup check-tile nip ]
    [ + ] 
    map-reduce
    2nip
    ;

: check-grid ( grid -- squares ) dup length [0..b) [ 2dup check-row nip ] [ + ] map-reduce nip ;

: day3-part1 ( seq -- n ) check-grid ;

: run-day3-part1 ( -- ) 3 day 1 part given as-strings day3-part1 . ;


! What the fuck do you mean rotated squares!!!

! We want to check each of the following
! Original square, original square shifted down 1 / back 1, original square shifted down 2 / back 2 up 


:: is-rotated-square ( grid row column a b -- is-rotated-square ) 
    ! What do we need to check
    !
    ! column + a, row + b
    ! -->a
    !    v
    !    b
    !
    ! column - b, row + a
    ! b<--
    ! v
    ! a
    ! 
    ! column + a - b, row + a + b

    ! column + a, row + b
    grid row b + column a + is-tree
    ! column - b, row + a
    [ grid row a + column b - is-tree ] [ f ] if
    ! column + a - b, row + a + b
    [ grid row a + b + column a + b - is-tree ] [ f ] if
    ;

: rotated-squares-of-size ( grid row column size -- num-rotated-squares )
    ! So we have size
    ! We need to check size-0 0
    !                  size-1 1
    !                  size-n n
    dup [0..b)
    [ 
        ! grid row column size n
        2dup -
        ! grid row column size n size-n
        swap
        ! grid row column size size-n n
        rot
        ! grid row column size-n n size
        [
            ! grid row column size-n n
            [ 3dup ] 2dip
            ! grid row column grid row column size-n n
            is-rotated-square 
            ! grid row column is_rotated_square
        ] dip
        ! grid row column is_rotated_square size
        swap
        ! grid row column size is_rotated_square
    ]
    filter
    length
    ! grid row column size rotated_square_count
    4nip
    ;


: rotated-squares ( grid row column -- num-rotated-squares )
    ! We need to keep the grid here, so we need grid row column 
    over
    ! grid row column row
    reach
    ! grid row column row grid
    nth
    ! grid row column row'
    dupd
    ! grid row column column row'
    nth
    ! grid row column tile
    grid-tree =
    ! grid row column is-tree
    [
        ! so now we need the min of width - 1 or height - 1
        ! grid row column
        pick length 1 -
        ! grid row column (height-1)
        reach 0 swap nth length 1 - 
        ! grid row column (height-1) (width-1)
        min
        ! We already know this is going to be greater than 0, so no need to test that case
        [1..b]
        ! Now we have a list of sizes to check
        [
            ! grid row column size
            4dup rotated-squares-of-size nip
        ] [ + ] map-reduce 
        3nip
    ]
    [
        ! No tree, skip
        3drop
        0
    ]
    if

    ;


! So now that we can check each individual tile, we just need to do it per row
: check-row-rot ( grid row -- squares )
    over dupd nth length 
    [0..b)
    [ 3dup rotated-squares nip ]
    [ + ] 
    map-reduce
    2nip
    ;

: check-grid-rot ( grid -- squares ) dup length [0..b) [ 2dup check-row-rot nip ] [ + ] map-reduce nip ;

: day3-part2 ( seq -- n ) check-grid-rot ;

: run-day3-part2 ( -- ) 3 day 1 part given as-strings day3-part2 . ;