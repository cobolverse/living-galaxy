       IDENTIFICATION DIVISION.
       PROGRAM-ID. GALAXY.
      *----------------------------------------------------------------
      * Makes a galaxy from SEED: 240 stars in two arms round a bulge,
      * each with a class, a name and a number of worlds, the lanes to
      * its six nearest, and the four stars the houses start from. The
      * same seed makes the same galaxy, here and in GnuCOBOL.
      *----------------------------------------------------------------
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       78 STAR-TOTAL               VALUE 240.
      * An arm turns this many radians for each light year out. BACKDROP
      * draws the dust with the same number.
       78 WIND                     VALUE 0.045.
       01 FIRST-PARTS-TEXT.
          05 FILLER                PIC X(36) VALUE
             "Al BelCorDraEl FenGalHalIs Jo KelKor".
          05 FILLER                PIC X(36) VALUE
             "LyrMirNorOr PelQuiRasSerTavUl VesYor".
       01 FIRST-PARTS REDEFINES FIRST-PARTS-TEXT.
          05 FIRST-PART            PIC X(3) OCCURS 24 TIMES.
       01 MIDDLE-PARTS-TEXT        PIC X(32) VALUE
             "a e i o u anarenerilinorula iao ".
       01 MIDDLE-PARTS REDEFINES MIDDLE-PARTS-TEXT.
          05 MIDDLE-PART           PIC X(2) OCCURS 16 TIMES.
       01 LAST-PARTS-TEXT          PIC X(48) VALUE
             "ba dorga huskarlonmirnaxon prarisronsa thavaszan".
       01 LAST-PARTS REDEFINES LAST-PARTS-TEXT.
          05 LAST-PART             PIC X(3) OCCURS 16 TIMES.
       LOCAL-STORAGE SECTION.
       01 LUCK-SEED                PIC S9(9) COMP-5.
       01 LUCK                     COMP-1.
       01 SIDES                    PIC S9(9) COMP-5.
       01 ROLL                     PIC S9(9) COMP-5.
       01 N                        PIC S9(9) COMP-5.
       01 M                        PIC S9(9) COMP-5.
       01 K                        PIC S9(9) COMP-5.
       01 SLOT                     PIC S9(9) COMP-5.
       01 TRY-NO                   PIC S9(9) COMP-5.
       01 CLASHES                  PIC S9(9) COMP-5.
       01 OUT-FAR                  COMP-1.
       01 ANGLE                    COMP-1.
       01 X                        COMP-1.
       01 Y                        COMP-1.
       01 Z                        COMP-1.
       01 APART                    COMP-1.
       01 BEST                     COMP-1.
       01 WANT-X                   COMP-1.
       01 WANT-Z                   COMP-1.
       01 NEAREST.
          05 NEAREST-FAR           COMP-1 OCCURS 7 TIMES.
          05 NEAREST-STAR          PIC S9(9) COMP-5 OCCURS 7 TIMES.
       01 SYLLABLE                 PIC X(3).
       01 A-NAME                   PIC X(10).
       01 P                        PIC S9(9) COMP-5.
       01 Q                        PIC S9(9) COMP-5.
       LINKAGE SECTION.
       01 SEED                     PIC S9(9) COMP-5.
       COPY STARS.
       01 STAR-NAMES.
          05 STAR-NAME             PIC X(10) OCCURS 240 TIMES.
       PROCEDURE DIVISION USING SEED STARS STAR-LANES HOMES STAR-NAMES.
       MAKE-A-GALAXY.
           COMPUTE LUCK-SEED = FUNCTION MOD(SEED * 31 + 88, 714025)
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > STAR-TOTAL
               PERFORM PLACE-A-STAR
               PERFORM CLASS-A-STAR
               PERFORM NAME-A-STAR
           END-PERFORM
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > STAR-TOTAL
               PERFORM FIND-THE-LANES
           END-PERFORM
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 4
               PERFORM CHOOSE-A-HOME
           END-PERFORM
           GOBACK.

      * LUCK from 0 to 1, and ROLL, a whole number from 0 to SIDES - 1.
       ROLL-THE-DICE.
           COMPUTE LUCK-SEED = FUNCTION MOD(LUCK-SEED * 1366 + 150889,
                                            714025)
           COMPUTE LUCK = LUCK-SEED / 714025
           COMPUTE ROLL = LUCK-SEED * SIDES / 714025.

      * One star in five is in the bulge. Stars keep three light years
      * apart, so that each can be pointed at; after forty tries the
      * last place will do.
       PLACE-A-STAR.
           MOVE 1 TO CLASHES
           PERFORM VARYING TRY-NO FROM 1 BY 1
                   UNTIL TRY-NO > 40 OR CLASHES = 0
               PERFORM TRY-A-PLACE
           END-PERFORM
           MOVE X TO STAR-X(N)
           MOVE Y TO STAR-Y(N)
           MOVE Z TO STAR-Z(N).

       TRY-A-PLACE.
           MOVE 100 TO SIDES
           PERFORM ROLL-THE-DICE
           IF FUNCTION MOD(N, 5) = 0
               COMPUTE OUT-FAR = 2 + LUCK * 22
               PERFORM ROLL-THE-DICE
               COMPUTE ANGLE = LUCK * 6.2831853
           ELSE
               COMPUTE OUT-FAR = 14 + 82 * FUNCTION SQRT(LUCK)
               PERFORM ROLL-THE-DICE
               COMPUTE ANGLE = OUT-FAR * WIND
                             + (LUCK - 0.5) * 1.5
               IF FUNCTION MOD(N, 2) = 0
                   ADD 3.1415927 TO ANGLE
               END-IF
           END-IF
           COMPUTE X = OUT-FAR * FUNCTION SIN(ANGLE)
           COMPUTE Z = OUT-FAR * FUNCTION COS(ANGLE)
           PERFORM ROLL-THE-DICE
           COMPUTE Y = (LUCK - 0.5) * (3 + 400 / (OUT-FAR + 20))
           MOVE 0 TO CLASHES
           PERFORM VARYING M FROM 1 BY 1 UNTIL M >= N
               COMPUTE APART = (STAR-X(M) - X) ** 2
                             + (STAR-Z(M) - Z) ** 2
               IF APART < 10
                   ADD 1 TO CLASHES
               END-IF
           END-PERFORM.

      * Red stars are the most common and blue ones the rarest.
       CLASS-A-STAR.
           MOVE 100 TO SIDES
           PERFORM ROLL-THE-DICE
           EVALUATE TRUE
               WHEN ROLL < 38
                   MOVE 1 TO STAR-CLASS(N)
                   MOVE 1.0 TO STAR-R(N)
                   MOVE 0.36 TO STAR-G(N)
                   MOVE 0.18 TO STAR-B(N)
                   MOVE 0.7 TO STAR-SIZE(N)
               WHEN ROLL < 60
                   MOVE 2 TO STAR-CLASS(N)
                   MOVE 1.0 TO STAR-R(N)
                   MOVE 0.60 TO STAR-G(N)
                   MOVE 0.26 TO STAR-B(N)
                   MOVE 0.85 TO STAR-SIZE(N)
               WHEN ROLL < 79
                   MOVE 3 TO STAR-CLASS(N)
                   MOVE 1.0 TO STAR-R(N)
                   MOVE 0.84 TO STAR-G(N)
                   MOVE 0.52 TO STAR-B(N)
                   MOVE 1.0 TO STAR-SIZE(N)
               WHEN ROLL < 92
                   MOVE 4 TO STAR-CLASS(N)
                   MOVE 0.88 TO STAR-R(N)
                   MOVE 0.92 TO STAR-G(N)
                   MOVE 1.0 TO STAR-B(N)
                   MOVE 1.2 TO STAR-SIZE(N)
               WHEN OTHER
                   MOVE 5 TO STAR-CLASS(N)
                   MOVE 0.42 TO STAR-R(N)
                   MOVE 0.62 TO STAR-G(N)
                   MOVE 1.0 TO STAR-B(N)
                   MOVE 1.5 TO STAR-SIZE(N)
           END-EVALUATE
           MOVE 7 TO SIDES
           PERFORM ROLL-THE-DICE
           COMPUTE STAR-WORLDS(N) = ROLL + 1.

      * Two or three syllables, and no two stars with the same name.
       NAME-A-STAR.
           MOVE 1 TO CLASHES
           PERFORM VARYING TRY-NO FROM 1 BY 1
                   UNTIL TRY-NO > 40 OR CLASHES = 0
               PERFORM TRY-A-NAME
           END-PERFORM
           MOVE A-NAME TO STAR-NAME(N).

       TRY-A-NAME.
           MOVE SPACES TO A-NAME
           MOVE 1 TO P
           MOVE 24 TO SIDES
           PERFORM ROLL-THE-DICE
           MOVE FIRST-PART(ROLL + 1) TO SYLLABLE
           PERFORM ADD-A-SYLLABLE
           MOVE 16 TO SIDES
           PERFORM ROLL-THE-DICE
           MOVE MIDDLE-PART(ROLL + 1) TO SYLLABLE
           PERFORM ADD-A-SYLLABLE
           PERFORM ROLL-THE-DICE
           MOVE LAST-PART(ROLL + 1) TO SYLLABLE
           PERFORM ADD-A-SYLLABLE
           MOVE 0 TO CLASHES
           PERFORM VARYING M FROM 1 BY 1 UNTIL M >= N
               IF STAR-NAME(M) = A-NAME
                   ADD 1 TO CLASHES
               END-IF
           END-PERFORM.

       ADD-A-SYLLABLE.
           PERFORM VARYING Q FROM 1 BY 1 UNTIL Q > 3
               IF SYLLABLE(Q:1) NOT = SPACE
                   MOVE SYLLABLE(Q:1) TO A-NAME(P:1)
                   ADD 1 TO P
               END-IF
           END-PERFORM.

      * The six nearest, kept in order as each star is looked at. The
      * seventh place is where the one that drops out goes.
       FIND-THE-LANES.
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 7
               MOVE 1000000 TO NEAREST-FAR(K)
               MOVE 0 TO NEAREST-STAR(K)
           END-PERFORM
           PERFORM VARYING M FROM 1 BY 1 UNTIL M > STAR-TOTAL
               IF M NOT = N
                   COMPUTE APART = (STAR-X(M) - STAR-X(N)) ** 2
                                 + (STAR-Y(M) - STAR-Y(N)) ** 2
                                 + (STAR-Z(M) - STAR-Z(N)) ** 2
                   IF APART < NEAREST-FAR(6)
                       PERFORM TAKE-A-PLACE
                   END-IF
               END-IF
           END-PERFORM
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 6
               MOVE NEAREST-STAR(K) TO STAR-NEXT(N, K)
               COMPUTE STAR-FAR(N, K) =
                       FUNCTION SQRT(NEAREST-FAR(K))
               COMPUTE STAR-YEARS(N, K) = 3 + STAR-FAR(N, K) * 0.6
           END-PERFORM.

       TAKE-A-PLACE.
           MOVE 6 TO SLOT
           PERFORM UNTIL SLOT < 1
               IF NEAREST-FAR(SLOT) > APART
                   MOVE NEAREST-FAR(SLOT) TO NEAREST-FAR(SLOT + 1)
                   MOVE NEAREST-STAR(SLOT) TO NEAREST-STAR(SLOT + 1)
                   MOVE APART TO NEAREST-FAR(SLOT)
                   MOVE M TO NEAREST-STAR(SLOT)
                   SUBTRACT 1 FROM SLOT
               ELSE
                   MOVE 0 TO SLOT
               END-IF
           END-PERFORM.

      * A house to each quarter, half way out: the nearest star there.
      * It is given at least three worlds.
       CHOOSE-A-HOME.
           COMPUTE WANT-X = 58 * FUNCTION SIN(K * 1.5707963 + 0.4)
           COMPUTE WANT-Z = 58 * FUNCTION COS(K * 1.5707963 + 0.4)
           MOVE 1000000 TO BEST
           PERFORM VARYING M FROM 1 BY 1 UNTIL M > STAR-TOTAL
               COMPUTE APART = (STAR-X(M) - WANT-X) ** 2
                             + (STAR-Z(M) - WANT-Z) ** 2
               IF APART < BEST
                   MOVE APART TO BEST
                   MOVE M TO HOME-STAR(K)
               END-IF
           END-PERFORM
           MOVE HOME-STAR(K) TO M
           IF STAR-WORLDS(M) < 3
               MOVE 3 TO STAR-WORLDS(M)
           END-IF.
