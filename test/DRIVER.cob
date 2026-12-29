       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRIVER.
      *----------------------------------------------------------------
      * Runs the CPU programs in GnuCOBOL and prints what they give,
      * a line each, for test/gnucobol.test.mjs to hold cobgl to. The
      * argument is the seed.
      *----------------------------------------------------------------
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ARG                      PIC X(9).
       01 SEED                     PIC S9(9) COMP-5.
       01 N                        PIC S9(9) COMP-5.
       01 M                        PIC S9(9) COMP-5.
       01 K                        PIC S9(9) COMP-5.
       01 TIMES-ROUND              PIC S9(9) COMP-5.
       COPY STARS.
       01 STAR-NAMES.
          05 STAR-NAME             PIC X(10) OCCURS 240 TIMES.
       COPY PEOPLE.
       COPY WORLDS.
       01 FROM-STAR                PIC S9(9) COMP-5.
       01 TO-STAR                  PIC S9(9) COMP-5.
       01 ROUTE-FAR                COMP-1.
       01 STOP-TOTAL               PIC S9(9) COMP-5.
       01 STOPS.
          05 STOP-STAR             PIC S9(9) COMP-5
                                   OCCURS 240 TIMES.
       01 ORBIT-CLOCK              COMP-1.
       01 PLANET-TOTAL             PIC S9(9) COMP-5.
       01 FLIGHT.
          05 LEFT-X                COMP-1 VALUE 1.
          05 LEFT-Y                COMP-1 VALUE 2.
          05 LEFT-Z                COMP-1 VALUE 3.
          05 GOAL-X                COMP-1 VALUE -7.
          05 GOAL-Y                COMP-1 VALUE 4.
          05 GOAL-Z                COMP-1 VALUE 9.
          05 FLIGHT-RISE           COMP-1 VALUE 1.5.
          05 FLIGHT-DONE           COMP-1.
       01 FLYING.
          05 FLY                   COMP-1 OCCURS 6 TIMES.
       01 WHOLE                    PIC -(9)9.
       01 PART                     PIC -(6)9.9(4).
       PROCEDURE DIVISION.
       MAIN-LINE.
           ACCEPT ARG FROM COMMAND-LINE
           COMPUTE SEED = FUNCTION NUMVAL(ARG)
           CALL "GALAXY" USING SEED STARS STAR-LANES HOMES STAR-NAMES
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 240
               DISPLAY "NAME " STAR-NAME(N)
               MOVE STAR-X(N) TO PART
               DISPLAY "PLACE " PART
               MOVE STAR-Y(N) TO PART
               DISPLAY "PLACE " PART
               MOVE STAR-Z(N) TO PART
               DISPLAY "PLACE " PART
               MOVE STAR-CLASS(N) TO WHOLE
               DISPLAY "STAR " WHOLE
               MOVE STAR-WORLDS(N) TO WHOLE
               DISPLAY "STAR " WHOLE
               PERFORM VARYING K FROM 1 BY 1 UNTIL K > 6
                   MOVE STAR-NEXT(N, K) TO WHOLE
                   DISPLAY "LANE " WHOLE
                   MOVE STAR-YEARS(N, K) TO WHOLE
                   DISPLAY "LANE " WHOLE
               END-PERFORM
           END-PERFORM
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 4
               MOVE HOME-STAR(K) TO WHOLE
               DISPLAY "HOME " WHOLE
           END-PERFORM
           PERFORM LIVE-A-WHILE
           PERFORM FIND-SOME-WAYS
           PERFORM VISIT-SOME-STARS
           PERFORM VARYING N FROM 0 BY 1 UNTIL N > 10
               COMPUTE FLIGHT-DONE = N / 10
               CALL "FLIGHT" USING FLIGHT FLYING
               PERFORM VARYING K FROM 1 BY 1 UNTIL K > 6
                   MOVE FLY(K) TO PART
                   DISPLAY "FLIGHT " PART
               END-PERFORM
           END-PERFORM
           STOP RUN.

      * Twelve hundred years, and how things stand every hundred.
       LIVE-A-WHILE.
           MOVE 0 TO YEAR-NO
           COMPUTE LIFE-SEED = FUNCTION MOD(SEED * 17 + 4, 714025)
           PERFORM VARYING TIMES-ROUND FROM 1 BY 1
                   UNTIL TIMES-ROUND > 1200
               CALL "PEOPLES" USING STARS STAR-LANES HOMES YEAR-NO
                    LIFE-SEED COLONIES FLEET NEWS-TOTAL NEWS
               PERFORM VARYING K FROM 1 BY 1 UNTIL K > NEWS-TOTAL
                   MOVE NEWS-KIND(K) TO WHOLE
                   DISPLAY "NEWS " WHOLE
                   MOVE NEWS-STAR(K) TO WHOLE
                   DISPLAY "NEWS " WHOLE
               END-PERFORM
               IF FUNCTION MOD(TIMES-ROUND, 100) = 0
                   PERFORM TAKE-STOCK
               END-IF
           END-PERFORM.

       TAKE-STOCK.
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 240
               MOVE HOUSE(N) TO WHOLE
               DISPLAY "COLONY " WHOLE
               MOVE PEOPLE(N) TO WHOLE
               DISPLAY "COLONY " WHOLE
               MOVE VISITS(N) TO WHOLE
               DISPLAY "COLONY " WHOLE
           END-PERFORM
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 160
               MOVE SHIP-LOAD(N) TO WHOLE
               DISPLAY "SHIP " WHOLE
               MOVE SHIP-TO(N) TO WHOLE
               DISPLAY "SHIP " WHOLE
               MOVE SHIP-GONE(N) TO WHOLE
               DISPLAY "SHIP " WHOLE
           END-PERFORM.

       FIND-SOME-WAYS.
           PERFORM VARYING N FROM 1 BY 7 UNTIL N > 240
               MOVE N TO FROM-STAR
               COMPUTE TO-STAR = 241 - N
               CALL "ROUTE" USING STAR-LANES FROM-STAR TO-STAR
                    ROUTE-FAR STOP-TOTAL STOPS
               MOVE ROUTE-FAR TO PART
               DISPLAY "FAR " PART
               MOVE STOP-TOTAL TO WHOLE
               DISPLAY "STOPS " WHOLE
           END-PERFORM.

       VISIT-SOME-STARS.
           PERFORM VARYING N FROM 1 BY 9 UNTIL N > 240
               MOVE STAR-WORLDS(N) TO PLANET-TOTAL
               CALL "WORLDS" USING SEED N PLANET-TOTAL WORLD-TOTAL
                    HOME-WORLD WORLDS
               MOVE 100 TO ORBIT-CLOCK
               CALL "ORBITS" USING ORBIT-CLOCK WORLD-TOTAL WORLDS
                    WORLD-PLACES
               MOVE WORLD-TOTAL TO WHOLE
               DISPLAY "WORLDS " WHOLE
               MOVE HOME-WORLD TO WHOLE
               DISPLAY "WORLDS " WHOLE
               PERFORM VARYING M FROM 1 BY 1 UNTIL M > WORLD-TOTAL
                   MOVE WORLD-KIND(M) TO WHOLE
                   DISPLAY "WORLDS " WHOLE
                   MOVE WORLD-FAR(M) TO PART
                   DISPLAY "ORBIT " PART
                   MOVE WORLD-X(M) TO PART
                   DISPLAY "ORBIT " PART
                   MOVE WORLD-Y(M) TO PART
                   DISPLAY "ORBIT " PART
                   MOVE WORLD-Z(M) TO PART
                   DISPLAY "ORBIT " PART
               END-PERFORM
           END-PERFORM.
