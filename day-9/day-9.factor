! Copyright (C) 2026 Your name.
! See https://factorcode.org/license.txt for BSD license.
USING: vectors accessors kernel sequences strings combinators math sets arrays formatting util-aoc sequences.generalizations sequences.extras ranges literals ;
IN: day-9


CONSTANT: obstruction CHAR: #
: obstruction? ( char -- ? ) obstruction = ; 
CONSTANT: damaged CHAR: .
: damaged? ( char -- ? ) damaged = ;
CONSTANT: vertical CHAR: |
: vertical? ( char -- ? ) vertical = ; 
CONSTANT: horizontal CHAR: -
: horizontal? ( char -- ? ) horizontal = ;
CONSTANT: below-right CHAR: F
: below-right? ( char -- ? ) below-right = ;
CONSTANT: below-left CHAR: 7
: below-left? ( char -- ? ) below-left = ;
CONSTANT: above-right CHAR: L
: above-right? ( char -- ? ) above-right = ;
CONSTANT: above-left CHAR: J
: above-left? ( char -- ? ) above-left = ;


: base-cost ( char -- n )
    {
        { vertical [ 2 ] }
        { horizontal [ 3 ] }
        { below-right [ 5 ] }
        { below-left [ 7 ] }
        { above-right [ 11 ] }
        { above-left [ 13 ] }
        [ drop 0 ]
    } case
    ;

TUPLE: mainboard
    { mb-grid vector read-only }
    { mb-width integer read-only }
    { mb-height integer read-only }
    ;

:: <mainboard> ( strs -- mainboard )
    strs [ >vector ] map >vector :> grid
    strs length :> height
    0 strs nth length :> width
    grid width height mainboard boa ;

:: print-time ( mb -- n )
    mb mb-grid>> [ :> ( line y )
        line
        [ :> ( trace x )
            trace base-cost 1 y + x 1000 * + *
        ] map-index sum
    ] map-index sum ;

:: place-trace ( mb x y char -- ) char x y mb mb-grid>> nth set-nth ;

:: trace-at ( mb x y -- char ) 
    x 0 < y 0 < or x mb mb-width>> >= y mb mb-height>> >= or or
    [
        obstruction
    ]
    [
        x y mb mb-grid>> nth nth
    ]
    if
    ;

: dump ( mb -- )
    mb-grid>> [
        >string "%s\n" printf
    ] each
    ;

! This just returns whether or not it can solve the trace
:: solve-trace ( mainboard x y -- ? )
    ! If this is being called, we have to assume that the trace is '.' for quickness
    mainboard x 1 - y trace-at :> left
    mainboard x 1 + y trace-at :> right
    mainboard x y 1 + trace-at :> below
    mainboard x y 1 - trace-at :> above

    ! So what are the conditions for a trace to be solvable
    ! It either has to be "obstructed" on two sides, or have in connections on 2 sides
    ! So lets do those as 2 different checks in this function

    left obstruction? left vertical? or left above-left? left below-left? or or :> left-obstructed
    right obstruction? right vertical? or right above-right? right below-right? or or :> right-obstructed
    below obstruction? below horizontal? or below below-right? below below-left? or or :> below-obstructed
    above obstruction? above horizontal? or above above-right? above above-left? or or :> above-obstructed
    left-obstructed right-obstructed below-obstructed above-obstructed 4array
    {
        {
            { t t f f }
            [
                ! left and right are obstructed, we place a vertical here
                mainboard x y vertical place-trace
                t
            ]
        }
        {
            { f f t t }
            [
                ! above and below are obstructed we place a horizontal here
                mainboard x y horizontal place-trace
                t
            ]
        }
        {
            { t f t f }
            [
                ! left and below are obstructed, we place an above right here
                mainboard x y above-right place-trace
                t
            ]
        }
        {
            { f t f t }
            [
                ! right and above are obstructed, we place a below left here
                mainboard x y below-left place-trace
                t
            ]
        }
        {
            { t f f t }
            [
                ! left and above are obstructed, we place a below right here
                mainboard x y below-right place-trace
                t
            ]
        }
        {
            { f t t f }
            [
                ! right and below are obstructed, we place an above left here
                mainboard x y above-left place-trace
                t
            ]
        }
        [
            drop ! This means we have to check the in connections
            left horizontal? left above-right? or left below-right? or :> in-left
            right horizontal? right above-left? or right below-left? or :> in-right
            above vertical? above below-left? or above below-right? or :> in-above
            below vertical? below above-left? or below above-right? or :> in-below
            in-left in-right in-below in-above 4array
            {
                {
                    { t t f f }
                    [
                        ! left and right are connected, we place a horizontal here
                        mainboard x y horizontal place-trace
                        t
                    ]
                }
                {
                    { f f t t }
                    [
                        ! above and below are connected we place a vertical here
                        mainboard x y vertical place-trace
                        t
                    ]
                }
                {
                    { t f t f }
                    [
                        ! left and below are connected, we place a below left here
                        mainboard x y below-left place-trace
                        t
                    ]
                }
                {
                    { f t f t }
                    [
                        ! right and above are obstructed, we place an above right here
                        mainboard x y above-right place-trace
                        t
                    ]
                }
                {
                    { t f f t }
                    [
                        ! left and above are connected, we place an above left here
                        mainboard x y above-left place-trace
                        t
                    ]
                }
                {
                    { f t t f }
                    [
                        ! right and below are connected, we place a below right here
                        mainboard x y below-right place-trace
                        t
                    ]
                }
                [ drop f ]
            } case
        ]
    } case
    ;

:: damaged-neighbors ( mainboard x y -- damaged )
    ! When the trace is solved
    V{ } clone :> to-add
    mainboard x 1 + y trace-at damaged?
    [
        x 1 + y 2array to-add push
    ] when
    mainboard x 1 - y trace-at damaged?
    [
        x 1 - y 2array to-add push
    ] when
    mainboard x y 1 + trace-at damaged?
    [
        x y 1 + 2array to-add push
    ] when
    mainboard x y 1 - trace-at damaged?
    [
        x y 1 - 2array to-add push
    ] when
    to-add
    ;

:: solve-recurse ( mainboard queue -- )
    HS{ } clone :> new-queue
    queue
    [ first2 :> ( x y )
        ! First we make sure this trace is still damaged, it could possibly had already been solved from the first time
        mainboard x y trace-at damaged?
        [
            mainboard x y solve-trace
            [
                new-queue mainboard x y damaged-neighbors union! drop
            ] when
        ] when
    ] each
    new-queue cardinality 0 >
    [
        mainboard new-queue members solve-recurse
    ] when
    ;

:: solve ( mainboard -- )
    ! First we need to set up the initial queue
    HS{ } clone :> initial-queue
    mainboard mb-width>> 1 - :> max-x
    mainboard mb-height>> 1 - :> max-y
    ! First check the corners as these should be immediately solvable
    mainboard 0 0 trace-at damaged? [ { 0 0 } initial-queue adjoin ] when
    mainboard max-x 0 trace-at damaged? [ { max-x 0 } initial-queue adjoin ] when
    mainboard 0 max-y trace-at damaged? [ { 0 max-y } initial-queue adjoin ] when
    mainboard max-x max-y trace-at damaged? [ { max-x max-y } initial-queue adjoin ] when
    mainboard mb-grid>>
    ! And for any on grid point check its neighbrs
    [ :> ( row y )
        row
        [ :> ( e x )
            e damaged? not [ initial-queue mainboard x y damaged-neighbors union! drop ] when
        ] each-index
    ] each-index
    mainboard initial-queue members solve-recurse
    ;

:: place-and-propagate ( mainboard x y char -- )
    mainboard x y char place-trace
    mainboard dup x y damaged-neighbors solve-recurse
    ;

:: trace-at-assuming ( mainboard x y x1 y1 X -- trace )
    x x1 = y y1 = and X and mainboard x y trace-at or
    ;

! CONSTANT: UP 0
! CONSTANT: DOWN 1
! CONSTANT: LEFT 2
! CONSTANT: RIGHT 3
SYMBOL: UP
SYMBOL: DOWN
SYMBOL: LEFT
SYMBOL: RIGHT

:: would-cycle-recurse ( mainboard x1 y1 x2 y2 B x y D -- ? )
    x x1 = y y1 = and
    [
        t
    ]
    [
        ! This is where we have to go to the next step
        ! First check if we are actually "virtually checking B"
        mainboard x y x2 y2 B trace-at-assuming :> tile
        
        D tile 2array
        {
            { ${ DOWN  vertical    } [ mainboard x1 y1 x2 y2 B x     y 1 + DOWN  would-cycle-recurse ] }
            { ${ UP    vertical    } [ mainboard x1 y1 x2 y2 B x     y 1 - UP    would-cycle-recurse ] }
            { ${ RIGHT horizontal  } [ mainboard x1 y1 x2 y2 B x 1 + y     RIGHT would-cycle-recurse ] }
            { ${ LEFT  horizontal  } [ mainboard x1 y1 x2 y2 B x 1 - y     LEFT  would-cycle-recurse ] }
            { ${ RIGHT above-left  } [ mainboard x1 y1 x2 y2 B x     y 1 - UP    would-cycle-recurse ] }
            { ${ DOWN  above-left  } [ mainboard x1 y1 x2 y2 B x 1 - y     LEFT  would-cycle-recurse ] }
            { ${ LEFT  above-right } [ mainboard x1 y1 x2 y2 B x     y 1 - UP    would-cycle-recurse ] }
            { ${ DOWN  above-right } [ mainboard x1 y1 x2 y2 B x 1 + y     RIGHT would-cycle-recurse ] }
            { ${ RIGHT below-left  } [ mainboard x1 y1 x2 y2 B x     y 1 + DOWN  would-cycle-recurse ] }
            { ${ UP    below-left  } [ mainboard x1 y1 x2 y2 B x 1 - y     LEFT  would-cycle-recurse ] }
            { ${ LEFT  below-right } [ mainboard x1 y1 x2 y2 B x     y 1 + DOWN  would-cycle-recurse ] }
            { ${ UP    below-right } [ mainboard x1 y1 x2 y2 B x 1 + y     RIGHT would-cycle-recurse ] }
            [ drop f ]
        } case
    ] if
    ;

: exits ( tile -- seq )
    {
        { $ vertical    [ { 0 -1 UP   } { 0  1 DOWN } 2array ] }
        { $ horizontal  [ { -1 0 LEFT } { 1  0 RIGHT } 2array ] }
        { $ above-left  [ { 0 -1 UP   } { -1 0 LEFT } 2array ] }
        { $ above-right [ { 0 -1 UP   } { 1  0 RIGHT } 2array ] }
        { $ below-left  [ { 0 1 DOWN  } { -1 0 LEFT } 2array ] }
        { $ below-right [ { 0 1 DOWN  } { 1  0 RIGHT } 2array ] }
        [ drop { } ]
    }
    case ;

:: would-cycle? ( mainboard x1 y1 A x2 y2 B -- ? ) A exits [ first3 :> ( dx dy D ) mainboard x1 y1 x2 y2 B x1 dx + y1 dy + D would-cycle-recurse ] any? ;


! lookup is ( x y -- tile )
:: valid-at-check ( tile x y lookup -- ? )
    ! First check if any of it's exits go into an obstruction or one that doesn't have an exit back towards it
    tile exits [ 2 head ] map :> t-exits
    t-exits
    [ first2 :> ( dx dy ) 
        x dx + y dy + lookup call( x y -- tile ) :> neighbor
        dx neg :> rdx
        dy neg :> rdy
        rdx rdy 2array :> reverse_delta
        ! Is the neighbor damaged or is the reverse direction an exit of the neighbor, if not then this is invalid
        neighbor damaged? reverse_delta neighbor exits [ 2 head ] map member? or
    ] all?
    [
        ! Now we check the 4 neighbors to see the reverse
        { { 1 0 } { -1 0 } { 0 -1 } { 0 1 } }
        [ first2 :> ( dx dy )
            x dx + y dy + lookup call( x y -- tile ) :> neighbor
            neighbor damaged?
            [
                t
            ]
            [
                neighbor exits [ 2 head ] map [ first2 :> ( ndx ndy ) ndx dx + 0 = ndy dy + 0 = and ] filter
                [ first2 :> ( ndx ndy )
                    ndx neg :> rdx
                    ndy neg :> rdy
                    rdx rdy 2array :> reverse_delta
                    reverse_delta t-exits member?
                ] all?
            ] if
        ] all?
    ]
    [
        f
    ]
    if
    ;


:: valid-at ( mainboard x y -- seq )
    ${ vertical horizontal above-left above-right below-left below-right }
    [ :> tile
        tile x y [
            :> ( lx ly )
            mainboard lx ly trace-at
        ] valid-at-check
    ] filter ;

:: valid-at-assuming ( mainboard x y x1 y1 X -- seq )
    ${ vertical horizontal above-left above-right below-left below-right }
    [ :> tile
        tile x y [
            :> ( lx ly )
            mainboard lx ly x1 y1 X trace-at-assuming
        ] valid-at-check
    ] filter ;

:: solve-pair ( mainboard x1 y1 x2 y2 -- ? )
    mainboard x1 y1 trace-at damaged?
    mainboard x2 y2 trace-at damaged? and [
        mainboard x1 y1 valid-at [ :> A
            mainboard x2 y2 x1 y1 A valid-at-assuming
            [ :> B mainboard x1 y1 A x2 y2 B would-cycle? not ] filter
            [ A swap 2array ] map
        ] map-concat :> pairs

        pairs [ first ] map members :> As
        pairs [ second ] map members :> Bs

        f
        As length 1 = [ drop mainboard x1 y1 As first place-and-propagate t ] when
        Bs length 1 = [ drop mainboard x2 y2 Bs first place-and-propagate t ] when
    ] [
        f
    ] if ;

:: solve-x-pairs ( mb -- ? )
    mb mb-width>> 1 -
    [0..b)
    [ :> x
        mb mb-height>>
        [0..b)
        [ :> y
            mb x y x 1 + y solve-pair
        ] filter
        empty? not
    ] filter
    empty? not
    ;
:: solve-y-pairs ( mb -- ? )
    mb mb-height>> 1 -
    [0..b)
    [ :> y
        mb mb-width>>
        [0..b)
        [ :> x
            mb x y x y 1 + solve-pair
        ] filter
        empty? not
    ] filter
    empty? not
    ;

: shake ( mb -- ? ) dup solve-x-pairs swap solve-y-pairs or ;

: shake-and-bake ( mb -- ) dup shake [ shake-and-bake ] [ drop ] if ;

: complete-solve ( mb -- ) dup solve shake-and-bake ;

: day9-part1 ( seq -- n ) <mainboard> dup solve print-time ;

: run-day9-part1 ( -- ) 9 day 1 part given as-strings day9-part1 "%u\n" printf ;

: day9-part2 ( seq -- n ) <mainboard> dup complete-solve print-time ;

: run-day9-part2 ( -- ) 9 day 1 part given as-strings day9-part2 "%u\n" printf ;