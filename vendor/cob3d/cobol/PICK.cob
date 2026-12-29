       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICK.
      *----------------------------------------------------------------
      * Which actor of CAST is under the pointer, on the CPU. A ray
      * goes out from the eye through POINTER-X, POINTER-Y (from -1 to
      * 1, as PIN has them). Each actor is first a ball round its
      * place, as big as its shape. If the ray meets the ball, it is
      * turned and sized into the shape's own space, and held to every
      * triangle there that faces it, as CRAFT draws them. The nearest
      * is HIT-ACTOR, a row of CAST from 1, or 0 for none.
      *
      * A finger is not a needle. With SLACK, how far off the ray may
      * be for each unit it goes, a ray that meets nothing takes the
      * actor it passed nearest to, if that is within the slack.
      *----------------------------------------------------------------
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 ACTOR-NO                 PIC S9(9) COMP-5.
       01 ACTOR-ROW                PIC S9(9) COMP-5.
       01 ACTOR-COL                PIC S9(9) COMP-5.
       01 RANGE-NO                 PIC S9(9) COMP-5.
       01 CORNER-NO                PIC S9(9) COMP-5.
       01 LAST-CORNER              PIC S9(9) COMP-5.
       01 R                        PIC S9(9) COMP-5.
       01 K                        PIC S9(9) COMP-5.
       01 I                        PIC S9(9) COMP-5.
       01 XX                       COMP-2.
       01 YY                       COMP-2.
       01 MAG                      COMP-2.
       01 SIZE-OF                  COMP-2.
       01 RADIUS                   COMP-2.
       01 OFF-X                    COMP-2.
       01 OFF-Y                    COMP-2.
       01 OFF-Z                    COMP-2.
       01 ALONG                    COMP-2.
       01 APART-2                  COMP-2.
       01 MISS                     COMP-2.
       01 BEST-MISS                COMP-2.
       01 NEAR-ACTOR               PIC S9(9) COMP-5.
       01 NEAR-ALONG               COMP-2.
       01 TURN-BACK.
          05 QX                    COMP-2.
          05 QY                    COMP-2.
          05 QZ                    COMP-2.
          05 QW                    COMP-2.
       01 WAY.
          05 WX                    COMP-2.
          05 WY                    COMP-2.
          05 WZ                    COMP-2.
       01 ONCE.
          05 CX                    COMP-2.
          05 CY                    COMP-2.
          05 CZ                    COMP-2.
       01 TURNED.
          05 TX                    COMP-2.
          05 TY                    COMP-2.
          05 TZ                    COMP-2.
      * The ray in the shape's own space.
       01 LOCAL-RAY.
          05 LF-X                  COMP-2.
          05 LF-Y                  COMP-2.
          05 LF-Z                  COMP-2.
          05 LW-X                  COMP-2.
          05 LW-Y                  COMP-2.
          05 LW-Z                  COMP-2.
       01 THREE-CORNERS.
          05 TC OCCURS 3 TIMES.
             10 TC-X               COMP-2.
             10 TC-Y               COMP-2.
             10 TC-Z               COMP-2.
       01 SIDES.
          05 E1-X                  COMP-2.
          05 E1-Y                  COMP-2.
          05 E1-Z                  COMP-2.
          05 E2-X                  COMP-2.
          05 E2-Y                  COMP-2.
          05 E2-Z                  COMP-2.
          05 P-X                   COMP-2.
          05 P-Y                   COMP-2.
          05 P-Z                   COMP-2.
          05 S-X                   COMP-2.
          05 S-Y                   COMP-2.
          05 S-Z                   COMP-2.
          05 Q-X                   COMP-2.
          05 Q-Y                   COMP-2.
          05 Q-Z                   COMP-2.
       01 DET                      COMP-2.
       01 U                        COMP-2.
       01 V                        COMP-2.
       01 T                        COMP-2.
       LINKAGE SECTION.
       01 POINTER-AT.
          05 POINTER-X             COMP-2.
          05 POINTER-Y             COMP-2.
          05 SLACK                 COMP-2.
          05 ACTOR-TOTAL           PIC S9(9) COMP-5.
       COPY SHAPES.
       COPY CAST.
       COPY GPU.
       01 EYE.
          05 EYE-X                 COMP-2.
          05 EYE-Y                 COMP-2.
          05 EYE-Z                 COMP-2.
       01 RAY.
          05 RAY-X                 COMP-2.
          05 RAY-Y                 COMP-2.
          05 RAY-Z                 COMP-2.
       01 HIT.
          05 HIT-ACTOR             PIC S9(9) COMP-5.
          05 HIT-DISTANCE          COMP-2.
       PROCEDURE DIVISION USING POINTER-AT SHAPE-CORNERS SHAPE-RANGES
                                ACTOR-PLACES ACTOR-TURNS ACTOR-MORES
                                VIEW EYE RAY HIT.
       FIND-THE-ACTOR.
           PERFORM MAKE-THE-RAY
           MOVE 0 TO HIT-ACTOR NEAR-ACTOR NEAR-ALONG
           MOVE 1000000000000 TO HIT-DISTANCE
           MOVE SLACK TO BEST-MISS
           PERFORM VARYING ACTOR-NO FROM 0 BY 1
                   UNTIL ACTOR-NO >= ACTOR-TOTAL
               PERFORM TRY-THE-ACTOR
           END-PERFORM
           IF HIT-ACTOR = 0
               MOVE 0 TO HIT-DISTANCE
               IF NEAR-ACTOR > 0
                   MOVE NEAR-ACTOR TO HIT-ACTOR
                   MOVE NEAR-ALONG TO HIT-DISTANCE
               END-IF
           END-IF
           GOBACK.

      * VIEW is the lens times the camera. Its W row is the way ahead,
      * and its X and Y rows are the ways to the side and overhead,
      * each as long as the lens makes it: over its length twice, one
      * step across the screen.
       MAKE-THE-RAY.
           COMPUTE XX = VIEW-X(1) ** 2 + VIEW-X(2) ** 2
                      + VIEW-X(3) ** 2
           COMPUTE YY = VIEW-Y(1) ** 2 + VIEW-Y(2) ** 2
                      + VIEW-Y(3) ** 2
           COMPUTE RAY-X = VIEW-W(1) + VIEW-X(1) * POINTER-X / XX
                         + VIEW-Y(1) * POINTER-Y / YY
           COMPUTE RAY-Y = VIEW-W(2) + VIEW-X(2) * POINTER-X / XX
                         + VIEW-Y(2) * POINTER-Y / YY
           COMPUTE RAY-Z = VIEW-W(3) + VIEW-X(3) * POINTER-X / XX
                         + VIEW-Y(3) * POINTER-Y / YY
           COMPUTE MAG = FUNCTION SQRT(RAY-X ** 2 + RAY-Y ** 2
                                     + RAY-Z ** 2)
           COMPUTE RAY-X = RAY-X / MAG
           COMPUTE RAY-Y = RAY-Y / MAG
           COMPUTE RAY-Z = RAY-Z / MAG.

       TRY-THE-ACTOR.
           COMPUTE ACTOR-ROW = FUNCTION INTEGER(ACTOR-NO / 1024) + 1
           COMPUTE ACTOR-COL = FUNCTION MOD(ACTOR-NO, 1024) + 1
           COMPUTE RANGE-NO = MORE-SHAPE(ACTOR-ROW, ACTOR-COL) + 1.5
           IF RANGE-NO < 2
               EXIT PARAGRAPH
           END-IF
           MOVE PLACE-SIZE(ACTOR-ROW, ACTOR-COL) TO SIZE-OF
           IF NOT SIZE-OF > 0
               EXIT PARAGRAPH
           END-IF
           COMPUTE RADIUS = RANGE-RADIUS(RANGE-NO) * SIZE-OF
           COMPUTE OFF-X = PLACE-X(ACTOR-ROW, ACTOR-COL) - EYE-X
           COMPUTE OFF-Y = PLACE-Y(ACTOR-ROW, ACTOR-COL)
                         - EYE-Y
           COMPUTE OFF-Z = PLACE-Z(ACTOR-ROW, ACTOR-COL) - EYE-Z
           COMPUTE ALONG = OFF-X * RAY-X + OFF-Y * RAY-Y
                         + OFF-Z * RAY-Z
           COMPUTE APART-2 = OFF-X ** 2 + OFF-Y ** 2 + OFF-Z ** 2
                           - ALONG ** 2
           IF ALONG > 0 AND SLACK > 0
               COMPUTE MISS = (FUNCTION SQRT(FUNCTION MAX(0, APART-2))
                             - RADIUS) / ALONG
               IF MISS < BEST-MISS
                   MOVE MISS TO BEST-MISS
                   COMPUTE NEAR-ACTOR = ACTOR-NO + 1
                   MOVE ALONG TO NEAR-ALONG
               END-IF
           END-IF
           IF APART-2 > RADIUS ** 2 OR ALONG + RADIUS < 0
              OR ALONG - RADIUS > HIT-DISTANCE
               EXIT PARAGRAPH
           END-IF
           PERFORM INTO-THE-SHAPE
           COMPUTE LAST-CORNER = RANGE-FIRST(RANGE-NO)
                               + RANGE-COUNT(RANGE-NO) - 3
           PERFORM VARYING CORNER-NO FROM RANGE-FIRST(RANGE-NO) BY 3
                   UNTIL CORNER-NO > LAST-CORNER
               PERFORM TRY-THE-TRIANGLE
           END-PERFORM.

      * The other way round from CRAFT: moved, turned back, and sized.
       INTO-THE-SHAPE.
           COMPUTE QX = 0 - TURN-X(ACTOR-ROW, ACTOR-COL)
           COMPUTE QY = 0 - TURN-Y(ACTOR-ROW, ACTOR-COL)
           COMPUTE QZ = 0 - TURN-Z(ACTOR-ROW, ACTOR-COL)
           MOVE TURN-W(ACTOR-ROW, ACTOR-COL) TO QW
           COMPUTE WX = 0 - OFF-X / SIZE-OF
           COMPUTE WY = 0 - OFF-Y / SIZE-OF
           COMPUTE WZ = 0 - OFF-Z / SIZE-OF
           PERFORM TURN-THE-WAY
           MOVE TX TO LF-X
           MOVE TY TO LF-Y
           MOVE TZ TO LF-Z
           MOVE RAY-X TO WX
           MOVE RAY-Y TO WY
           MOVE RAY-Z TO WZ
           PERFORM TURN-THE-WAY
           MOVE TX TO LW-X
           MOVE TY TO LW-Y
           MOVE TZ TO LW-Z.

       TURN-THE-WAY.
           COMPUTE CX = QY * WZ - QZ * WY + QW * WX
           COMPUTE CY = QZ * WX - QX * WZ + QW * WY
           COMPUTE CZ = QX * WY - QY * WX + QW * WZ
           COMPUTE TX = WX + 2 * (QY * CZ - QZ * CY)
           COMPUTE TY = WY + 2 * (QZ * CX - QX * CZ)
           COMPUTE TZ = WZ + 2 * (QX * CY - QY * CX).

      * Moller and Trumbore's way: where the ray crosses the triangle,
      * measured along two of its sides.
       TRY-THE-TRIANGLE.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               COMPUTE R = FUNCTION INTEGER((CORNER-NO + I - 1)
                                            / 1024) + 1
               COMPUTE K = FUNCTION MOD(CORNER-NO + I - 1, 1024) + 1
               MOVE CORNER-X(R, K) TO TC-X(I)
               MOVE CORNER-Y(R, K) TO TC-Y(I)
               MOVE CORNER-Z(R, K) TO TC-Z(I)
           END-PERFORM
           COMPUTE E1-X = TC-X(2) - TC-X(1)
           COMPUTE E1-Y = TC-Y(2) - TC-Y(1)
           COMPUTE E1-Z = TC-Z(2) - TC-Z(1)
           COMPUTE E2-X = TC-X(3) - TC-X(1)
           COMPUTE E2-Y = TC-Y(3) - TC-Y(1)
           COMPUTE E2-Z = TC-Z(3) - TC-Z(1)
           COMPUTE P-X = LW-Y * E2-Z - LW-Z * E2-Y
           COMPUTE P-Y = LW-Z * E2-X - LW-X * E2-Z
           COMPUTE P-Z = LW-X * E2-Y - LW-Y * E2-X
           COMPUTE DET = E1-X * P-X + E1-Y * P-Y + E1-Z * P-Z
      *    Less than 0 is a triangle seen from behind.
           IF DET <= 0.000000000001
               EXIT PARAGRAPH
           END-IF
           COMPUTE S-X = LF-X - TC-X(1)
           COMPUTE S-Y = LF-Y - TC-Y(1)
           COMPUTE S-Z = LF-Z - TC-Z(1)
           COMPUTE U = S-X * P-X + S-Y * P-Y + S-Z * P-Z
           IF U < 0 OR U > DET
               EXIT PARAGRAPH
           END-IF
           COMPUTE Q-X = S-Y * E1-Z - S-Z * E1-Y
           COMPUTE Q-Y = S-Z * E1-X - S-X * E1-Z
           COMPUTE Q-Z = S-X * E1-Y - S-Y * E1-X
           COMPUTE V = LW-X * Q-X + LW-Y * Q-Y + LW-Z * Q-Z
           IF V < 0 OR U + V > DET
               EXIT PARAGRAPH
           END-IF
           COMPUTE T = (E2-X * Q-X + E2-Y * Q-Y + E2-Z * Q-Z) / DET
                     * SIZE-OF
           IF T > 0 AND T < HIT-DISTANCE
               MOVE T TO HIT-DISTANCE
               COMPUTE HIT-ACTOR = ACTOR-NO + 1
           END-IF.
