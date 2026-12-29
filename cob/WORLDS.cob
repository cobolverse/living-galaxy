       IDENTIFICATION DIVISION.
       PROGRAM-ID. WORLDS.
      *----------------------------------------------------------------
      * The worlds that go round one star, from the galaxy's SEED and
      * the star's number, so they are the same on every visit. Near
      * the star they are rock, in the middle there may be seas, and
      * further out come gas and ice. HOME-WORLD is the one people
      * would choose: the first with a sea, or else the first of rock,
      * or else the first there is.
      *----------------------------------------------------------------
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 LUCK-SEED                PIC S9(9) COMP-5.
       01 LUCK                     COMP-1.
       01 SIDES                    PIC S9(9) COMP-5.
       01 ROLL                     PIC S9(9) COMP-5.
       01 N                        PIC S9(9) COMP-5.
       01 M                        PIC S9(9) COMP-5.
       01 BEST                     PIC S9(9) COMP-5.
       01 WORTH                    PIC S9(9) COMP-5.
       01 OUT-FAR                  COMP-1.
       LINKAGE SECTION.
       01 SEED                     PIC S9(9) COMP-5.
       01 STAR-NO                  PIC S9(9) COMP-5.
       01 PLANET-TOTAL             PIC S9(9) COMP-5.
       COPY WORLDS.
       PROCEDURE DIVISION USING SEED STAR-NO PLANET-TOTAL WORLD-TOTAL
           HOME-WORLD WORLDS.
       MAKE-THE-WORLDS.
           COMPUTE LUCK-SEED = FUNCTION MOD(SEED * 31 + STAR-NO * 7919,
                                            714025)
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 16
               MOVE 0 TO WORLD-KIND(N) WORLD-ROUND(N) WORLD-RING(N)
                         WORLD-SIZE(N) WORLD-FAR(N)
           END-PERFORM
           MOVE PLANET-TOTAL TO WORLD-TOTAL
           MOVE 4.5 TO OUT-FAR
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > PLANET-TOTAL
               PERFORM MAKE-A-PLANET
           END-PERFORM
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > PLANET-TOTAL
               PERFORM MAYBE-A-MOON
           END-PERFORM
           PERFORM CHOOSE-A-HOME
           GOBACK.

       ROLL-THE-DICE.
           COMPUTE LUCK-SEED = FUNCTION MOD(LUCK-SEED * 1366 + 150889,
                                            714025)
           COMPUTE LUCK = LUCK-SEED / 714025
           COMPUTE ROLL = LUCK-SEED * SIDES / 714025.

       MAKE-A-PLANET.
           MOVE 100 TO SIDES
           PERFORM ROLL-THE-DICE
           EVALUATE TRUE
               WHEN N = 1
                   MOVE 11 TO WORLD-KIND(N)
               WHEN N < 4
                   IF ROLL < 55
                       MOVE 13 TO WORLD-KIND(N)
                   ELSE
                       MOVE 11 TO WORLD-KIND(N)
                   END-IF
               WHEN ROLL < 60
                   MOVE 12 TO WORLD-KIND(N)
               WHEN OTHER
                   MOVE 14 TO WORLD-KIND(N)
           END-EVALUATE
           PERFORM ROLL-THE-DICE
           EVALUATE WORLD-KIND(N)
               WHEN 12 COMPUTE WORLD-SIZE(N) = 1.5 + LUCK * 0.9
               WHEN 13 COMPUTE WORLD-SIZE(N) = 0.8 + LUCK * 0.5
               WHEN OTHER COMPUTE WORLD-SIZE(N) = 0.45 + LUCK * 0.5
           END-EVALUATE
           IF WORLD-KIND(N) = 12 AND ROLL < 55
               MOVE 1 TO WORLD-RING(N)
           END-IF
           PERFORM ROLL-THE-DICE
      *    Room on either side for its ring and its moon.
           COMPUTE OUT-FAR = OUT-FAR + 0.6 + WORLD-SIZE(N) * 2.6
                           + LUCK * 1.4
           MOVE OUT-FAR TO WORLD-FAR(N)
           COMPUTE OUT-FAR = OUT-FAR + 0.4 + WORLD-SIZE(N) * 2.6
      *    Kepler's third law, on the page's clock.
           COMPUTE WORLD-YEAR(N) = 3.2 * WORLD-FAR(N) ** 1.5
           PERFORM ROLL-THE-DICE
           COMPUTE WORLD-START(N) = LUCK * 6.2831853
           PERFORM ROLL-THE-DICE
           COMPUTE WORLD-DAY(N) = 12 + LUCK * 24
           PERFORM ROLL-THE-DICE
           PERFORM PAINT-A-PLANET.

       PAINT-A-PLANET.
           EVALUATE WORLD-KIND(N)
               WHEN 11
                   COMPUTE WORLD-R(N) = 0.55 + LUCK * 0.32
                   COMPUTE WORLD-G(N) = 0.46 - LUCK * 0.06
                   COMPUTE WORLD-B(N) = 0.40 - LUCK * 0.2
               WHEN 12
                   COMPUTE WORLD-R(N) = 0.92 - LUCK * 0.55
                   COMPUTE WORLD-G(N) = 0.66 - LUCK * 0.05
                   COMPUTE WORLD-B(N) = 0.40 + LUCK * 0.45
               WHEN 13
                   MOVE 0.2 TO WORLD-R(N)
                   MOVE 0.45 TO WORLD-G(N)
                   MOVE 0.75 TO WORLD-B(N)
               WHEN OTHER
                   COMPUTE WORLD-R(N) = 0.66 + LUCK * 0.12
                   MOVE 0.85 TO WORLD-G(N)
                   MOVE 0.95 TO WORLD-B(N)
           END-EVALUATE.

      * Moons go after the planets in the table.
       MAYBE-A-MOON.
           MOVE 100 TO SIDES
           PERFORM ROLL-THE-DICE
           IF WORLD-SIZE(N) > 0.8 AND ROLL < 70
               ADD 1 TO WORLD-TOTAL
               MOVE WORLD-TOTAL TO M
               MOVE 11 TO WORLD-KIND(M)
               MOVE N TO WORLD-ROUND(M)
               COMPUTE WORLD-SIZE(M) = 0.16 + LUCK * 0.2
               COMPUTE WORLD-FAR(M) = WORLD-SIZE(N) * 1.5 + 0.6
               IF WORLD-RING(N) = 1
                   COMPUTE WORLD-FAR(M) = WORLD-SIZE(N) * 2.5
               END-IF
               PERFORM ROLL-THE-DICE
               COMPUTE WORLD-YEAR(M) = 14 + LUCK * 12
               MOVE WORLD-YEAR(M) TO WORLD-DAY(M)
               COMPUTE WORLD-START(M) = LUCK * 6.2831853
               MOVE 0.68 TO WORLD-R(M) WORLD-G(M)
               MOVE 0.71 TO WORLD-B(M)
           END-IF.

       CHOOSE-A-HOME.
           MOVE 1 TO HOME-WORLD
           MOVE 0 TO BEST
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > PLANET-TOTAL
               EVALUATE WORLD-KIND(N)
                   WHEN 13 MOVE 3 TO WORTH
                   WHEN 11 MOVE 2 TO WORTH
                   WHEN OTHER MOVE 1 TO WORTH
               END-EVALUATE
               IF WORTH > BEST
                   MOVE WORTH TO BEST
                   MOVE N TO HOME-WORLD
               END-IF
           END-PERFORM.
