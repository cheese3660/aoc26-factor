! Copyright (C) 2026 Your name.
! See https://factorcode.org/license.txt for BSD license.
USING: kernel util-aoc assocs quotations math hashtables hashtables.sequences assocs.extras splitting arrays sequences math.parser formatting accessors ranges combinators vectors strings math.matrices.elimination sets ;
IN: day-7

TUPLE: equation
    { coefficients hashtable read-only }
    { x integer read-only }
    { y integer read-only }
    ;

C: <equation> equation

:: >equation ( line -- eq )
    line " " split-slice :> elements
    elements first >string :> first_coef
    elements third "at" sequence=
    [
        elements last "," split-slice [ string>number ] map first2 :> ( x y )
        1 first_coef associate x y <equation> 
    ]
    [
        elements third "between" sequence=
        [
            3 elements nth >string :> second_coef
            elements last >string :> third_coef
            H{ } clone :> coefs
            1 first_coef coefs at+
            -1/2 second_coef coefs at+
            -1/2 third_coef coefs at+
            coefs 0 0 <equation>
        ]
        [
            ! We have a delta here
            elements third "," split-slice [ string>number ] map first2 :> ( x y )
            elements last >string :> second_coef
            H{ } clone :> coefs
            -1 second_coef coefs at+
            1 first_coef coefs at+
            coefs x y <equation>
        ]
        if
    ]
    if
    ;

: >equations ( lines -- eqs ) [ >equation ] map ;

:: variables ( eqs -- vars ) 
    eqs [ coefficients>> keys members ] [ union ] map-reduce :> unique-ids
    H{ } clone :> vars
    unique-ids length
    [0..b)
    [ :> idx
        idx idx unique-ids nth vars set-at
    ]
    each
    vars
    ;

TUPLE: solved_set
    { vars hashtable read-only }
    { mat vector read-only }
    ;

:: solve ( equations -- solution ) 
    equations variables :> vars
    vars assoc-size :> num_vars
    V{ } clone :> mat
    equations
    [ :> equation
        num_vars 2 + 0 <array> >vector :> vec

        equation coefficients>>
        [  :> ( name coef )
            name vars at :> idx
            coef idx vec set-nth
            coef idx vec set-nth
        ] assoc-each

        equation x>> num_vars vec set-nth
        equation y>> num_vars 1 + vec set-nth
        vec mat push
    ] each
    vars mat solution solved_set boa 
    ;

:: point ( sol id -- xy/f )
    id sol vars>> at :> val
    sol mat>> [ :> row val row nth 1 = [ row 2 head* [ 0 = not ] filter length 1 = ] [ f ] if  ] find :> ( idx elt )
    elt [ last2 2array ] [ f ] if*
    ;

    
: day7-part1 ( seq -- x y ) >equations solve "SHOVEL" point first2 ;

: run-day7-part1 ( -- ) 7 day 1 part given as-strings day7-part1 "%u,%u\n" printf ;

: day7-part2 ( seq -- x y ) >equations solve "X" point first2 ;

: run-day7-part2 ( -- ) 7 day 1 part given as-strings day7-part2 "%u,%u\n" printf ;