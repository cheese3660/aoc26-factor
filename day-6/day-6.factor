! Copyright (C) 2026 Your name.
! See https://factorcode.org/license.txt for BSD license.
USING: kernel assocs biassocs math sequences sets splitting math.parser arrays
    accessors hash-sets locals math.order combinators prettyprint util-aoc math.functions formatting io 
    math.matrices math.matrices.extras ;
IN: day-6

TUPLE: grid
    { values biassoc }
    { max-x integer }
    { max-y integer }
    ;

: <grid> ( -- grid ) <bihash> 0 0 grid boa ;

! Get the node at a position
: node-at ( grid x y -- n/f ) 2array swap values>> at ;

! Get the position of a node
: node-pos ( n grid -- xy/f ) values>> value-at ;

: off-grid? ( x -- ? ) dup truncate = not ;

! NOTE: make sure to use local declarations more often for stuff like this
:: set-node ( g x y n -- )
    x off-grid? y off-grid? or
    [
        n x y "off-grid placement %u at %u,%u (off-grid) \n" sprintf throw
    ] when

    g [ y max ] change-max-y [ x max ] change-max-x drop
    n { x y } g values>> set-at
    ;

! Add a single directional edge to the adjacency H{ }
: add-single-edge ( adj from to -- )
    ! Okay first check if the adjency table has "from"
    [ 2dup swap at ] dip
    ! adj from <from> to
    swap
    [
        ! Create a new hash-set and add it to the adjacency map
        HS{ } clone reach reach swap [ dupd ] dip set-at
    ] unless*
    ! adj from to <from>
    2nipd
    ! to <from>
    adjoin
    ;

! Add a bidirectional edge to the adjaceny H{ }
: add-edge ( adj a b -- ) 3dup add-single-edge swap add-single-edge ;

! Add all the edges on a line
: add-edges ( adj line -- )
    ! Get the A value
    "-" split first2 [ string>number ] dip
    ! adj from tos
    "," split [ string>number ] map
    [
        ! adj from to
        3dup add-edge
        ! adj from to
        drop
        ! adj from
    ] each
    2drop
    ;

: >adjacency-graph ( seq -- adj )
    ! The incoming sequence is a list of strings that map to edges
    H{ } clone ! This is our resulting adjacency graph
    swap
    [
        ! adj line
        dupd add-edges
    ]
    each
    [
        ! Since we don't care any more 
        members
    ] map-values
    ;

:: place-first ( adj g keys -- keys )
    ! Find the first node with degree 2
    keys [ adj at length 2 = ] find nip :> key

    ! Place it
    key adj at first2 :> a :> b
    g 0 0 key set-node
    g 0 1 a set-node
    g 1 0 b set-node
    
    { key a b }
    ;

:: place-all-next ( adj g keys -- seq )
    V{ } clone :> placed
    keys members
    [   :> node ! Take the first argument
        node adj at :> neighbors ! This is the nodes neighbors
        neighbors length :> degree
        neighbors [ g node-pos ] map [ ] filter :> neighborhood ! These are all the current points adjacent to the neighbors as xy pairs
        neighbors [ g node-pos ] filter :> neighborhood-ids
        neighborhood length :> placed-degree
        

        placed-degree {
            {
                1 [
                    
                    neighborhood-ids first :> n-id
                    n-id adj at length :> neighbor-degree
                    ! if it has degree < 4 and one neighbor that's placed of degree > 2
                    degree 4 < neighbor-degree 2 > and
                    [
                        ! We only work on one neighbor when degree is less than 4
                        neighborhood first first2 :> y :> x

                        ! We can't have both so we do 2 when clauses
                        ! at x=0,y place it at 0, y + 1
                        x 0 =
                        [
                            g 0 y 1 + node set-node
                            node placed push
                        ] when
                        
                        ! at x,y=0 place it at x + 1, 0
                        y 0 =
                        [
                            g x 1 + 0 node set-node
                            node placed push
                        ] when
                    ] when 
                ]
            }
            {
                ! if it has 2 neighbors that are placed
                2 [
                    neighborhood first2 
                        first2 :> y1 :> x1
                        first2 :> y2 :> x2

                    ! on the same X
                    x1 x2 =
                    [
                        ! Place it at the middle Y

                        g x1 y1 y2 + 2 / node set-node
                    ]
                    [
                        ! on the same Y
                        y1 y2 =
                        [
                            g x1 x2 + 2 / y1 node set-node
                        ]
                        [
                            ! So now we have to find the diagonal that isn't set
                            g x1 y2 node-at
                            [
                                g x2 y1 node set-node
                            ]
                            [
                                g x1 y2 node set-node
                            ]
                            if
                        ]
                        if
                    ]
                    if
                    node placed push
                ]
            }
            { 
                ! if it has 3 neighbors that are placed
                3 [
                    neighborhood first3
                        first2 :> y1 :> x1
                        first2 :> y2 :> x2
                        first2 :> y3 :> x3


                    x1 x2 =
                    [
                        g x1 y3 node set-node
                    ] when

                    x2 x3 =
                    [
                        g x2 y1 node set-node
                    ] when

                    x1 x3 =
                    [
                        g x1 y2 node set-node
                    ] when

                    y1 y2 = 
                    [
                        g x3 y1 node set-node
                    ] when

                    y2 y3 =
                    [
                        g x1 y2 node set-node
                    ] when
                    
                    y1 y3 =
                    [
                        g x2 y1 node set-node
                    ] when

                    node placed push
                ]
            }
            { 
                ! If it has 4 neighbors that are placed
                4 [
                    neighborhood first4
                        first2 :> y1 :> x1
                        first2 :> y2 :> x2
                        first2 :> y3 :> x3
                        first2 :> y4 :> x4

                    ! Place at the middle
                    g x1 x2 x3 x4 + + + 4 / y1 y2 y3 y4 + + + 4 / node set-node
                    node placed push
                ]
            }
            [ drop ]
        } case
    ]
    each
    placed
    ;

:: place-all ( adj g keys -- )
    keys cardinality 0 =
    [
        ! We still have keys to be placed
        adj g keys place-all-next :> to-remove
        to-remove [ keys delete ] each
        to-remove length 0 = 
        [
            "Unable to solve graph" throw
        ]
        when
        adj g keys place-all
    ] unless
    ;


: >grid ( adj -- grid )
    <grid>
    ! adj, grid
    over keys
    ! adj, grid, keys
    3dup place-first
    ! adj, grid, keys, already-placed
    [ >hash-set ] dip [ over delete ] each ! Get the hash set of remaining  values
    ! adj, grid, keys, we want to put grid at the top
    swapd
    ! grid, adj, keys
    overd
    ! grid, adj, grid, keys
    place-all
    ;

: day6-part1 ( seq -- n ) >adjacency-graph >grid dup max-x>> 2 / over max-y>> 2 / node-at ;

: run-day6-part1 ( -- ) 6 day 1 part given as-strings day6-part1 . ;


! Alrighty, this should be easy enough
CONSTANT: P' { { 47 29 56 } { 30 59 35 } { 1 1 1 } } ! Our target points given by the input

:: transform-source ( grid -- mat )
    1 grid node-pos first2 :> ( x1 y1 )
    2 grid node-pos first2 :> ( x2 y2 )
    3 grid node-pos first2 :> ( x3 y3 )
    { { x1 x2 x3 } { y1 y2 y3 } { 1 1 1 } }
    ;

:: >M ( grid -- mat )
    P' grid transform-source multiplicative-inverse mdot
    ;

: transform ( mat xy -- xy ) 1 suffix mdotv 2 head ;

: day6-part2 ( seq -- xy ) >adjacency-graph >grid dup >M 2026 pick node-pos transform nip ;

: run-day6-part2 ( -- ) 6 day 1 part given as-strings day6-part2 first2 "%u,%u\n" printf ;