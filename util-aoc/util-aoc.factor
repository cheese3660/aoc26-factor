! Copyright (C) 2026 Lexi.
! See https://factorcode.org/license.txt for BSD license.
USING: io.encodings.utf8 kernel sequences math.parser io.files ;
IN: util-aoc

! General purpose utilites for the advent of code

! Set this to the root of the aoc repository for using this

CONSTANT: aoc-root "C:\\Users\\arall\\Documents\\aoc26-factor\\"

: day ( n -- string ) number>string "day-" prepend aoc-root prepend ;
: part ( n string -- string ) number>string "part-" prepend "\\" prepend append ;
: example ( string -- string ) ".example" append ;
: example-n ( string n -- string ) number>string "-" prepend ".example" prepend append ;
: given ( string -- string ) ".given" append ; 
: as-numbers ( string -- seq ) utf8 file-lines [ string>number ] map ;
: as-strings ( string -- seq ) utf8 file-lines ;
: as-string ( string -- string ) utf8 file-contents ;