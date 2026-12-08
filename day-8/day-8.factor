! Copyright (C) 2026 Your name.
! See https://factorcode.org/license.txt for BSD license.
USING: math math.functions kernel ranges sequences strings splitting math.parser util-aoc formatting ;
IN: day-8

! Compute the radical in the triangular number formula
: T-R ( x -- n ) 8 * 1 + sqrt 1 - 2 / ;

! Get the index of a triangular number
: T-idx ( x -- n ) T-R ceiling truncate >integer ;

: T-n ( x -- n ) dup 1 + * 2 / ;

! Now we just do the math as laid out in the problem statement
: rev-idx ( x -- n )
    ! Want: T_N - x + N
    dup T-idx
    ! have: x N
    dup T-n
    ! have: x N T_N
    + swap -
    ;


! Now time for the length based index of X, this repeats while X > l where l is the index of the seed
! Memoized because when doing multiple computations this will repeat
MEMO: l-idx ( l x -- n ) 2dup >= [ nip ] [ dupd swap - rev-idx l-idx ] if ;

! Finally we put it all together

: password ( seq start length -- n )
    [ dup length ] 2dip
    [0..b)
    [
        ! seq seq_len start offset
        over +
        ! seq seq_len start actual_index
        pick swap l-idx 1 -
        ! seq seq_len start compressed_index
        reach nth
    ]
    map >string 3nip
    ;

! Then we just do some simple parsing
:: >password_params ( seq -- seq start length )
    seq first " " split last >string :> seed
    seq second " " split last string>number :> start
    seq third " " split last string>number :> length
    seed start length
    ;

: day8-part1 ( seq -- str ) >password_params password ;

: run-day8-part1 ( -- ) 8 day 1 part given as-strings day8-part1 "%s\n" printf ;

: day8-part2 ( seq -- str ) >password_params [ 100000000000000 + ] dip password ;

: run-day8-part2 ( -- ) 8 day 1 part given as-strings day8-part2 "%s\n" printf ;