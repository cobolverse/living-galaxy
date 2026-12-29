       IDENTIFICATION DIVISION.
       PROGRAM-ID. BACKDROP.
      *----------------------------------------------------------------
      * What is behind everything: for each pixel, the way the eye
      * looks through it. Over the galaxy (GALAXY-VIEW 1), that line
      * is followed through seven sheets of the disc, and the light
      * of its two arms, its bulge and the pink clouds where stars are
      * born is added up, less the dust along each arm's inner edge.
      * Near a star (GALAXY-VIEW 0), the disc is a band across the sky.
      *----------------------------------------------------------------
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      * The turn of an arm for each light year out, as in GALAXY.
       78 WIND                     VALUE 0.045.
       01 STAR-LIGHT               COMP-1 VALUE 1.4.
          88 STAR-LIGHT-RANGE      VALUE 0 THRU 5.
       01 ARM-LIGHT                COMP-1 VALUE 0.11.
          88 ARM-LIGHT-RANGE       VALUE 0 THRU 0.3.
       01 BULGE-LIGHT              COMP-1 VALUE 0.16.
          88 BULGE-LIGHT-RANGE     VALUE 0 THRU 1.
       01 DUST-LIGHT               COMP-1 VALUE 0.045.
          88 DUST-LIGHT-RANGE      VALUE 0 THRU 0.3.
       LOCAL-STORAGE SECTION.
       01 U                        COMP-1.
       01 V                        COMP-1.
       01 WAY-X                    COMP-1.
       01 WAY-Y                    COMP-1.
       01 WAY-Z                    COMP-1.
       01 MAG                      COMP-1.
       01 CELL-X                   COMP-1.
       01 CELL-Y                   COMP-1.
       01 CELL-Z                   COMP-1.
       01 FINE-NESS                COMP-1.
       01 LUCK                     COMP-1.
       01 LUCK-2                   COMP-1.
       01 LUCK-3                   COMP-1.
       01 STAR-SHINE               COMP-1.
       01 BAND                     COMP-1.
       01 LAYER-NO                 PIC S9(9) COMP-5.
      * A place on one of the sheets.
       01 SHEET-Y                  COMP-1.
       01 AHEAD-BY                 COMP-1.
       01 AT-X                     COMP-1.
       01 AT-Z                     COMP-1.
       01 OUT-FAR                  COMP-1.
       01 C-1                      COMP-1.
       01 S-1                      COMP-1.
       01 C-2                      COMP-1.
       01 S-2                      COMP-1.
       01 TURN-2                   COMP-1.
       01 IN-ARM                   COMP-1.
       01 LANE-DUST                COMP-1.
       01 EDGE                     COMP-1.
       01 THIN                     COMP-1.
       01 SHINE                    COMP-1.
       01 PINK                     COMP-1.
      * Noise on a sheet.
       01 GX                       COMP-1.
       01 GZ                       COMP-1.
       01 KX                       COMP-1.
       01 KZ                       COMP-1.
       01 FX                       COMP-1.
       01 FZ                       COMP-1.
       01 H-1                      COMP-1.
       01 H-2                      COMP-1.
       01 H-3                      COMP-1.
       01 H-4                      COMP-1.
       01 CLOUDS                   COMP-1.
       01 LOUD                     COMP-1.
       01 OCTAVE                   PIC S9(9) COMP-5.
       LINKAGE SECTION.
       COPY LOOK.
       COPY LIGHTS.
       01 GALAXY-VIEW              COMP-1.
       01 FRAME.
          05 SCREEN-W              COMP-1.
          05 SCREEN-H              COMP-1.
       01 PIXEL.
          05 PIXEL-X               COMP-1.
          05 PIXEL-Y               COMP-1.
       01 COLOR-OUT.
          05 OUT-R                 COMP-1.
          05 OUT-G                 COMP-1.
          05 OUT-B                 COMP-1.
       PROCEDURE DIVISION USING LOOK FRAME PIXEL COLOR-OUT.
       LOOK-UP.
           COMPUTE U = (PIXEL-X / SCREEN-W - 0.5) * VIEW-SPREAD
                     * VIEW-ASPECT
           COMPUTE V = (PIXEL-Y / SCREEN-H - 0.5) * VIEW-SPREAD
           COMPUTE WAY-X = AHEAD-X + SIDE-X * U + OVER-X * V
           COMPUTE WAY-Y = AHEAD-Y + SIDE-Y * U + OVER-Y * V
           COMPUTE WAY-Z = AHEAD-Z + SIDE-Z * U + OVER-Z * V
           COMPUTE MAG = FUNCTION SQRT(WAY-X ** 2 + WAY-Y ** 2
                                     + WAY-Z ** 2)
           COMPUTE WAY-X = WAY-X / MAG
           COMPUTE WAY-Y = WAY-Y / MAG
           COMPUTE WAY-Z = WAY-Z / MAG
           MOVE 0.0012 TO OUT-R
           MOVE 0.0016 TO OUT-G
           MOVE 0.0040 TO OUT-B
           MOVE 0 TO BAND
           IF GALAXY-VIEW > 0.5
               PERFORM VARYING LAYER-NO FROM 1 BY 1 UNTIL LAYER-NO > 7
                   PERFORM LIGHT-A-SHEET
               END-PERFORM
           ELSE
               PERFORM LIGHT-THE-BAND
           END-IF
           MOVE 45 TO FINE-NESS
           PERFORM VARYING LAYER-NO FROM 1 BY 1 UNTIL LAYER-NO > 2
               PERFORM FIND-A-STAR
               COMPUTE FINE-NESS = FINE-NESS * 2.1
           END-PERFORM
           GOBACK.

      * From inside, the disc is a band, brighter toward the middle.
       LIGHT-THE-BAND.
           COMPUTE BAND = WAY-X * 0.35 + WAY-Y * 0.9 - WAY-Z * 0.25
           COMPUTE BAND = FUNCTION EXP(0 - BAND * BAND * 14)
                  * (0.7 + 0.3 * FUNCTION SIN(WAY-X * 9 + WAY-Z * 7))
           COMPUTE OUT-R = OUT-R + BAND * DUST-LIGHT * 0.60
           COMPUTE OUT-G = OUT-G + BAND * DUST-LIGHT * 0.52
           COMPUTE OUT-B = OUT-B + BAND * DUST-LIGHT * 0.80.

      * Where the line of sight meets a sheet, if it does ahead of the
      * eye. Seen nearly from the side, a sheet is thinned, or it would
      * be a bright line, and so are all of them when the eye is down
      * among them, or they would be a fog with edges.
       LIGHT-A-SHEET.
           COMPUTE SHEET-Y = (LAYER-NO - 4) * 1.6
           IF FUNCTION ABS(WAY-Y) > 0.0005
               COMPUTE AHEAD-BY = (SHEET-Y - EYE-Y) / WAY-Y
               IF AHEAD-BY > 0
                   COMPUTE AT-X = EYE-X + WAY-X * AHEAD-BY
                   COMPUTE AT-Z = EYE-Z + WAY-Z * AHEAD-BY
                   COMPUTE OUT-FAR = FUNCTION SQRT(AT-X * AT-X
                                   + AT-Z * AT-Z) + 0.01
                   IF OUT-FAR < 135
                       PERFORM ADD-A-SHEET
                   END-IF
               END-IF
           END-IF.

      * The arms are where cos(2(angle - wind * r)) is 1: the angle
      * doubled comes from its sine and cosine, with no arc tangent.
       ADD-A-SHEET.
           COMPUTE THIN = FUNCTION EXP(0 - SHEET-Y * SHEET-Y * 0.09)
                  * FUNCTION MIN(1, 0.25 + FUNCTION ABS(WAY-Y) * 2)
                  * FUNCTION MIN(1, AHEAD-BY / 14)
                  * FUNCTION MIN(1, 0.1 + FUNCTION ABS(EYE-Y) / 45)
           PERFORM ADD-UP-THE-CLOUDS
           COMPUTE S-1 = AT-X / OUT-FAR
           COMPUTE C-1 = AT-Z / OUT-FAR
           COMPUTE S-2 = 2 * S-1 * C-1
           COMPUTE C-2 = C-1 * C-1 - S-1 * S-1
           COMPUTE TURN-2 = 2 * WIND * OUT-FAR + (CLOUDS - 0.5) * 1.6
           COMPUTE IN-ARM = 0.5 + 0.5 * (C-2 * FUNCTION COS(TURN-2)
                          + S-2 * FUNCTION SIN(TURN-2))
      *    The dust is a little inside the arm.
           COMPUTE TURN-2 = TURN-2 + 0.75
           COMPUTE LANE-DUST = 0.5 + 0.5 * (C-2 * FUNCTION COS(TURN-2)
                             + S-2 * FUNCTION SIN(TURN-2))
           COMPUTE LANE-DUST = LANE-DUST ** 8 * CLOUDS * 1.5
           COMPUTE EDGE = FUNCTION EXP(0 - (OUT-FAR / 78) ** 4)
           COMPUTE SHINE = (0.10 + IN-ARM ** 3) * EDGE * THIN
                         * (0.15 + CLOUDS * CLOUDS * 2.4) * ARM-LIGHT
           COMPUTE PINK = IN-ARM ** 6 * EDGE * THIN * ARM-LIGHT
                        * FUNCTION MAX(0, CLOUDS - 0.60) * 9
           COMPUTE MAG = FUNCTION EXP(0 - OUT-FAR * OUT-FAR * 0.004)
                       + 0.35 * FUNCTION EXP(0 - OUT-FAR * 0.055)
           COMPUTE MAG = MAG * BULGE-LIGHT * THIN
      *    What this sheet's dust hides of the sheets behind it.
           COMPUTE EDGE = 1 - FUNCTION MIN(0.6, LANE-DUST * EDGE * THIN
                        * 0.55)
           COMPUTE OUT-R = OUT-R * EDGE + SHINE * 0.62 + PINK * 1.0
                         + MAG * 1.0
           COMPUTE OUT-G = OUT-G * EDGE + SHINE * 0.78 + PINK * 0.28
                         + MAG * 0.76
           COMPUTE OUT-B = OUT-B * EDGE * EDGE + SHINE * 1.25
                         + PINK * 0.55 + MAG * 0.46.

      * Four octaves of noise on the sheet, from 0 to 1, in CLOUDS.
       ADD-UP-THE-CLOUDS.
           MOVE 0 TO CLOUDS
           MOVE 0.53 TO LOUD
           COMPUTE GX = AT-X * 0.075 + LAYER-NO * 0.35
           COMPUTE GZ = AT-Z * 0.075 + 40
           PERFORM VARYING OCTAVE FROM 1 BY 1 UNTIL OCTAVE > 4
               COMPUTE KX = FUNCTION INTEGER(GX)
               COMPUTE KZ = FUNCTION INTEGER(GZ)
               COMPUTE FX = GX - KX
               COMPUTE FZ = GZ - KZ
               COMPUTE FX = FX * FX * (3 - 2 * FX)
               COMPUTE FZ = FZ * FZ * (3 - 2 * FZ)
               COMPUTE H-1 = FUNCTION SIN(KX * 12.99 + KZ * 78.23)
                           * 4375.85
               COMPUTE H-2 = FUNCTION SIN(KX * 12.99 + 12.99
                           + KZ * 78.23) * 4375.85
               COMPUTE H-3 = FUNCTION SIN(KX * 12.99 + KZ * 78.23
                           + 78.23) * 4375.85
               COMPUTE H-4 = FUNCTION SIN(KX * 12.99 + 12.99
                           + KZ * 78.23 + 78.23) * 4375.85
               COMPUTE H-1 = H-1 - FUNCTION INTEGER(H-1)
               COMPUTE H-2 = H-2 - FUNCTION INTEGER(H-2)
               COMPUTE H-3 = H-3 - FUNCTION INTEGER(H-3)
               COMPUTE H-4 = H-4 - FUNCTION INTEGER(H-4)
               COMPUTE H-1 = H-1 + (H-2 - H-1) * FX
               COMPUTE H-3 = H-3 + (H-4 - H-3) * FX
               COMPUTE CLOUDS = CLOUDS + LOUD
                              * (H-1 + (H-3 - H-1) * FZ)
               COMPUTE LOUD = LOUD * 0.5
               COMPUTE GX = GX * 2.07 + 5
               COMPUTE GZ = GZ * 2.07 + 9
           END-PERFORM.

      * The far stars: space is cut into cells by the way the eye
      * looks, and each cell may have one.
       FIND-A-STAR.
           COMPUTE CELL-X = FUNCTION INTEGER(WAY-X * FINE-NESS)
           COMPUTE CELL-Y = FUNCTION INTEGER(WAY-Y * FINE-NESS)
           COMPUTE CELL-Z = FUNCTION INTEGER(WAY-Z * FINE-NESS)
           COMPUTE LUCK = FUNCTION SIN(CELL-X * 12.99 + CELL-Y * 78.23
                        + CELL-Z * 37.72 + LAYER-NO) * 4375.85
           COMPUTE LUCK = LUCK - FUNCTION INTEGER(LUCK)
           IF LUCK > 0.96 - BAND * 0.10
               COMPUTE LUCK-2 = LUCK * 917.3
               COMPUTE LUCK-2 = LUCK-2 - FUNCTION INTEGER(LUCK-2)
               COMPUTE LUCK-3 = LUCK * 5731.7
               COMPUTE LUCK-3 = LUCK-3 - FUNCTION INTEGER(LUCK-3)
      *        How far this pixel is from the star, across the sky.
               COMPUTE U = (CELL-X + 0.3 + LUCK-2 * 0.4) / FINE-NESS
               COMPUTE V = (CELL-Y + 0.3 + LUCK-3 * 0.4) / FINE-NESS
               COMPUTE STAR-SHINE = (CELL-Z + 0.5) / FINE-NESS
               COMPUTE MAG = FUNCTION SQRT(U * U + V * V
                           + STAR-SHINE * STAR-SHINE)
               COMPUTE STAR-SHINE = (U / MAG - WAY-X) ** 2
                            + (V / MAG - WAY-Y) ** 2
                            + (STAR-SHINE / MAG - WAY-Z) ** 2
               COMPUTE MAG = VIEW-SPREAD / SCREEN-H
               COMPUTE STAR-SHINE = FUNCTION EXP(0 - STAR-SHINE
                            / (MAG * MAG * 0.8))
                            * STAR-LIGHT * (0.12 + LUCK-2 * LUCK-2)
                            * (1 - GALAXY-VIEW * 0.75)
               COMPUTE OUT-R = OUT-R + STAR-SHINE
                             * (0.75 + LUCK-3 * 0.35)
               COMPUTE OUT-G = OUT-G + STAR-SHINE * 0.88
               COMPUTE OUT-B = OUT-B + STAR-SHINE
                             * (1.15 - LUCK-3 * 0.4)
           END-IF.
