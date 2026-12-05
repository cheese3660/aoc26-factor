! Copyright (C) 2026 Your name.
! See https://factorcode.org/license.txt for BSD license.
USING: math.parser sequences kernel math math.functions splitting sets util-aoc prettyprint hash-sets ;
IN: day-5

! Honestly this challenge vibes well with concatenative programming, as it is basically concatenative programming in its own right

! I AM UNSURE WHETHER A OR B CAN HAVE MULTIPLE DIGITS IN THE GENERAL CASE, SO WE'LL GO WITH YES

! ========== BASIC QUOTATION IMPLEMENTATIONS ============= !

! Convert a number to its octal representation and interpret that as decimal
: [oct] ( n -- n ) >oct string>number ;

! Convert a number to a string, take the last character off, and convert it back to a number
: [bksp] ( n -- n ) number>string 1 head* string>number 0 or ;

! ========== UNARY QUOTATION IMPLEMENTATIONS ============= !

! Convert a number to a string, prefix it with A and convert it back to a number
: [A] ( in A -- n ) swap number>string prepend string>number 0 or ;

! Multiply a number by A
: [*A] ( in A -- n ) * ;

! Divide a number by A
: [/A] ( in A -- n ) / truncate ;

! ========== BINARY QUOTATION IMPLEMENTATIONS ============ !

! Convert in to a string, swap every occurence of A with B, then convert back to a number
: [A->B] ( in A B -- n ) [ number>string ] 2dip replace string>number ;

! ============== PARSING IMPLEMENTATION ================== !

! BASIC OPERATORS
! Check if a value is [oct], and if so return the octal quote, else return 
: >[oct] ( seq -- quot/f ) "[oct]" sequence= [ [oct] ] and ;

! Check if a value is [bksp], and if so return the backspace quote, else return
: >[bksp] ( seq -- quot/f ) "[bksp]" sequence= [ [bksp] ] and ;


! Get the contents of a [...] button block
: [X]>X ( seq -- seq ) 1 tail-slice 1 head-slice* ;

! More complicated operators
: >[A->B] ( seq -- quot/f ) [X]>X "->" split-subseq dup length 2 = [ first2 [ [A->B] ] 2curry ] [ drop f ] if ;

: >[/A] ( seq -- quot/f ) [X]>X dup first CHAR: / = [ 1 tail-slice string>number [ [/A] ] curry ] [ drop f ] if ;

: >[*A] ( seq -- quot/f ) [X]>X dup first CHAR: * = [ 1 tail-slice string>number [ [*A] ] curry ] [ drop f ] if ;

: >[A] ( seq -- quot ) [X]>X [ [A] ] curry ;

! : >[...] ( seq -- quot ) { [ >[/A] ] [ >[*A] ] [ >[A->B] ] [ >[bksp] ] [ >[oct] ] [ >[A] ] } 0|| ;

: >[...] ( seq -- quot )
    dup >[/A]
    [ dup >[*A] ] unless*
    [ dup >[A->B] ] unless*
    [ dup >[bksp] ] unless*
    [ dup >[oct] ] unless*
    [ dup >[A] ] unless*
    nip
    ;

: compile-buttons ( seq -- seq ) " " split-slice [ >[...] ] map ;

! This takes a sequence of numbers to apply each button to individually and it returns a set from those numbers
: apply-buttons ( buttons seq -- set ) [ over [ dupd call( n -- n ) ] map nip ] map concat members nip ;

! Now we want to take the nth application

: nth-application ( buttons initial n -- joined )
    dup 0 =
    [
        ! Base case, the bottom application, we just return the initial set
        drop
        nip
    ]
    [
        ! So here we want to dip
        [ [ apply-buttons ] 2keep ] dip
        ! new-set buttons initial n

        ! what do we want from now
        ! we need initial U n-1th-application(new-set)
        ! meaning initial and new-set need to be swapped
        [ spin ] dip
        1 -
        nth-application
        union
    ]
    if
    ;


: day5-part1 ( seq -- n ) compile-buttons { 0 } 3 nth-application sum ;

: run-day5-part1 ( -- ) 5 day 1 part given as-string day5-part1 . ;


! Recursive stack follower, should make heavy use of tail call optimization
: until-end ( buttons output-set stack -- output-set )
    dup length 0 =
    [
        ! Base case, there is nothing left on the stack
        drop nip
    ]
    [
        ! There is something on the stack here
        dup pop 
        reach ! Get our set of buttons, at the 4th position
        [
            dupd call( n -- n ) ! Apply the button
            reach dupd in? ! And check if it is in the output set
            [
                drop ! We can completely ignore this next value if it is in the set
            ]
            [
                dup 10000 >=
                [
                    ! it's above 4 digits, meaning nothing will happen to it, skip this case
                    drop
                ]
                [
                    pick dupd push ! We push it to our stack for the next call to this function to handle
                    reach adjoin ! and adjoin it to our output set
                ]
                if
            ]
            if
        ]
        each
        ! buttons output-set stack element
        drop
        until-end
    ]
    if
    ;

! Set up the input to the recursion pipeline
: limit ( buttons -- set ) HS{ 0 } clone V{ 0 } clone until-end ;

: day5-part2 ( seq -- n ) compile-buttons limit members sum ;

: run-day5-part2 ( -- ) 5 day 1 part given as-string day5-part2 . ;