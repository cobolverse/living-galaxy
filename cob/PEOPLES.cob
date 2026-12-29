       IDENTIFICATION DIVISION.
       PROGRAM-ID. PEOPLES.
      *----------------------------------------------------------------
      * One year in the life of the galaxy. The first CALL, with
      * YEAR-NO 0, founds the four houses. Each CALL after it lets
      * people grow in number, moves every ship on, lands those that
      * have arrived, sends those in port on their way, and builds new
      * ones. Now and then a star flares and its worlds are left empty
      * for whoever comes next, so the map is never finished.
      *
      * Whole numbers only: GnuCOBOL gives the same history, exactly.
      *----------------------------------------------------------------
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       78 STAR-TOTAL               VALUE 240.
       78 SHIP-TOTAL               VALUE 160.
       78 SETTLERS                 VALUE 2000.
       78 CAN-SPARE                VALUE 20000.
       78 CAN-BUILD                VALUE 40000.
       LOCAL-STORAGE SECTION.
       01 SIDES                    PIC S9(9) COMP-5.
       01 ROLL                     PIC S9(9) COMP-5.
       01 N                        PIC S9(9) COMP-5.
       01 S                        PIC S9(9) COMP-5.
       01 K                        PIC S9(9) COMP-5.
       01 HERE                     PIC S9(9) COMP-5.
       01 THERE                    PIC S9(9) COMP-5.
       01 FREE-SHIP                PIC S9(9) COMP-5.
       01 ROOM-FOR                 PIC S9(9) COMP-5.
       01 GROWN                    PIC S9(9) COMP-5.
       01 WHAT-KIND                PIC S9(9) COMP-5.
       LINKAGE SECTION.
       COPY STARS.
       COPY PEOPLE.
       PROCEDURE DIVISION USING STARS STAR-LANES HOMES YEAR-NO
           LIFE-SEED COLONIES FLEET NEWS-TOTAL NEWS.
       LIVE-A-YEAR.
           MOVE 0 TO NEWS-TOTAL
           IF YEAR-NO = 0
               PERFORM FOUND-THE-HOUSES
           ELSE
               PERFORM VARYING N FROM 1 BY 1 UNTIL N > STAR-TOTAL
                   IF HOUSE(N) > 0
                       PERFORM GROW
                   END-IF
               END-PERFORM
               PERFORM VARYING S FROM 1 BY 1 UNTIL S > SHIP-TOTAL
                   EVALUATE SHIP-LOAD(S)
                       WHEN 0 CONTINUE
                       WHEN 1 PERFORM LEAVE-PORT
                       WHEN OTHER PERFORM SAIL-ON
                   END-EVALUATE
               END-PERFORM
               PERFORM BUILD-A-SHIP
               PERFORM LET-A-STAR-FLARE
           END-IF
           ADD 1 TO YEAR-NO
           GOBACK.

       ROLL-THE-DICE.
           COMPUTE LIFE-SEED = FUNCTION MOD(LIFE-SEED * 1366 + 150889,
                                            714025)
           COMPUTE ROLL = LIFE-SEED * SIDES / 714025.

       FOUND-THE-HOUSES.
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > STAR-TOTAL
               MOVE 0 TO HOUSE(N) PEOPLE(N) SINCE(N) VISITS(N)
           END-PERFORM
           PERFORM VARYING S FROM 1 BY 1 UNTIL S > SHIP-TOTAL
               MOVE 0 TO SHIP-LOAD(S) SHIP-HOUSE(S) SHIP-FROM(S)
                         SHIP-TO(S) SHIP-GONE(S) SHIP-NEEDS(S)
           END-PERFORM
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 4
               MOVE HOME-STAR(K) TO N
               MOVE K TO HOUSE(N)
               MOVE 90000 TO PEOPLE(N)
               MOVE 3 TO WHAT-KIND
               PERFORM TELL-THE-NEWS
      *        Three ships to begin with.
               COMPUTE FREE-SHIP = K * 3 - 2
               PERFORM VARYING S FROM FREE-SHIP BY 1
                       UNTIL S > FREE-SHIP + 2
                   MOVE 1 TO SHIP-LOAD(S)
                   MOVE K TO SHIP-HOUSE(S)
                   MOVE N TO SHIP-FROM(S) SHIP-TO(S)
               END-PERFORM
           END-PERFORM.

       TELL-THE-NEWS.
           IF NEWS-TOTAL < 8
               ADD 1 TO NEWS-TOTAL
               MOVE WHAT-KIND TO NEWS-KIND(NEWS-TOTAL)
               MOVE N TO NEWS-STAR(NEWS-TOTAL)
               MOVE HOUSE(N) TO NEWS-HOUSE(NEWS-TOTAL)
           END-IF.

      * Three in a hundred a year, until there is no more room.
       GROW.
           COMPUTE ROOM-FOR = 60000 + 60000 * STAR-WORLDS(N)
           COMPUTE GROWN = PEOPLE(N) * 3 / 100
           ADD GROWN TO PEOPLE(N)
           IF PEOPLE(N) > ROOM-FOR
               MOVE ROOM-FOR TO PEOPLE(N)
           END-IF.

       SAIL-ON.
           ADD 1 TO SHIP-GONE(S)
           IF SHIP-GONE(S) >= SHIP-NEEDS(S)
               PERFORM ARRIVE
           END-IF.

      * Settlers take an empty star for their house. If somebody was
      * there first they are made welcome, and stay as neighbours.
       ARRIVE.
           MOVE SHIP-TO(S) TO N
           IF SHIP-LOAD(S) = 3
               IF HOUSE(N) = 0
                   MOVE SHIP-HOUSE(S) TO HOUSE(N)
                   MOVE YEAR-NO TO SINCE(N)
                   MOVE 0 TO PEOPLE(N) VISITS(N)
                   MOVE 1 TO WHAT-KIND
                   PERFORM TELL-THE-NEWS
               END-IF
               ADD SETTLERS TO PEOPLE(N)
           END-IF
           ADD 1 TO VISITS(N)
           MOVE 1 TO SHIP-LOAD(S)
           MOVE N TO SHIP-FROM(S)
           MOVE 0 TO SHIP-GONE(S) SHIP-NEEDS(S).

      * A ship in port takes one of the six lanes. To an empty star it
      * takes settlers, if there are people to spare; otherwise goods.
      * In a port that has gone dark it leaves with nobody.
       LEAVE-PORT.
           MOVE 6 TO SIDES
           PERFORM ROLL-THE-DICE
           COMPUTE K = ROLL + 1
           MOVE SHIP-FROM(S) TO HERE
           MOVE STAR-NEXT(HERE, K) TO THERE
           MOVE 0 TO SHIP-NEEDS(S)
           IF HOUSE(THERE) > 0
               MOVE 2 TO SHIP-LOAD(S)
               MOVE STAR-YEARS(HERE, K) TO SHIP-NEEDS(S)
           ELSE
               IF PEOPLE(HERE) >= CAN-SPARE
                   SUBTRACT SETTLERS FROM PEOPLE(HERE)
                   MOVE 3 TO SHIP-LOAD(S)
                   MOVE STAR-YEARS(HERE, K) TO SHIP-NEEDS(S)
                   MOVE HOUSE(HERE) TO SHIP-HOUSE(S)
               END-IF
           END-IF
           IF SHIP-NEEDS(S) > 0
               MOVE THERE TO SHIP-TO(S)
           END-IF.

      * One star is asked each year, and builds if it is big enough.
       BUILD-A-SHIP.
           MOVE STAR-TOTAL TO SIDES
           PERFORM ROLL-THE-DICE
           COMPUTE N = ROLL + 1
           IF PEOPLE(N) >= CAN-BUILD
               MOVE 0 TO FREE-SHIP
               PERFORM VARYING S FROM 1 BY 1
                       UNTIL S > SHIP-TOTAL OR FREE-SHIP > 0
                   IF SHIP-LOAD(S) = 0
                       MOVE S TO FREE-SHIP
                   END-IF
               END-PERFORM
               IF FREE-SHIP > 0
                   MOVE 1 TO SHIP-LOAD(FREE-SHIP)
                   MOVE HOUSE(N) TO SHIP-HOUSE(FREE-SHIP)
                   MOVE N TO SHIP-FROM(FREE-SHIP) SHIP-TO(FREE-SHIP)
                   MOVE 0 TO SHIP-GONE(FREE-SHIP)
               END-IF
           END-IF.

      * One year in eight, one star, and never a house's first.
       LET-A-STAR-FLARE.
           COMPUTE SIDES = STAR-TOTAL * 8
           PERFORM ROLL-THE-DICE
           IF ROLL < STAR-TOTAL
               COMPUTE N = ROLL + 1
               IF HOUSE(N) > 0 AND N NOT = HOME-STAR(1)
                  AND N NOT = HOME-STAR(2) AND N NOT = HOME-STAR(3)
                  AND N NOT = HOME-STAR(4)
                   MOVE 2 TO WHAT-KIND
                   PERFORM TELL-THE-NEWS
                   MOVE 0 TO HOUSE(N) PEOPLE(N) VISITS(N)
                   MOVE YEAR-NO TO SINCE(N)
               END-IF
           END-IF.
