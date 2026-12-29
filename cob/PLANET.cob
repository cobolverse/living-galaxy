       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLANET.
      *----------------------------------------------------------------
      * The material of every star, world, ring and ship. It began as
      * cob3d's own star system's. Near a star, the sun is at 0, 0, 0
      * and lights everything in the star's colour (SUN-COLOR), as
      * brightly far away as near, so that the far worlds can be seen.
      * The paint number of a corner says what the surface is:
      *   1 a ship's hull       10 a star           11 rock
      *   12 gas, in bands      13 sea and land     14 ice
      *   15 a ring             20 a star seen from outside, plain
      * A world is worked out from the place on its ball (ON-SHAPE),
      * which is not turned: ON-AGE is how far round it has spun.
      * KIT-FLASH is how settled it is, from 0 to 1: the lights of
      * that many towns come on where it is night.
      *----------------------------------------------------------------
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SUN-LIGHT                COMP-1 VALUE 1.5.
          88 SUN-LIGHT-RANGE       VALUE 0 THRU 5.
       01 DARK-SIDE                COMP-1 VALUE 0.08.
          88 DARK-SIDE-RANGE       VALUE 0 THRU 0.5.
       01 AIR-LIGHT                COMP-1 VALUE 0.7.
          88 AIR-LIGHT-RANGE       VALUE 0 THRU 3.
       LOCAL-STORAGE SECTION.
       01 PAINT-NO                 PIC S9(9) COMP-5.
       01 MAG                      COMP-1.
       01 NX                       COMP-1.
       01 NY                       COMP-1.
       01 NZ                       COMP-1.
       01 SX                       COMP-1.
       01 SY                       COMP-1.
       01 SZ                       COMP-1.
       01 EX                       COMP-1.
       01 EY                       COMP-1.
       01 EZ                       COMP-1.
       01 LIT                      COMP-1.
       01 RIM                      COMP-1.
       01 HOW-ROUGH                COMP-1.
       01 AIR                      COMP-1.
       01 R                        COMP-1.
       01 G                        COMP-1.
       01 B                        COMP-1.
       01 GLOW                     COMP-1.
       01 TOWNS                    COMP-1.
       01 NIGHT                    COMP-1.
      * A place on the ball, spun, for the noise.
       01 X                        COMP-1.
       01 Y                        COMP-1.
       01 Z                        COMP-1.
       01 KX                       COMP-1.
       01 KY                       COMP-1.
       01 KZ                       COMP-1.
       01 FX                       COMP-1.
       01 FY                       COMP-1.
       01 FZ                       COMP-1.
       01 A-SIDE                   COMP-1.
       01 HIGH                     COMP-1.
       01 PART                     COMP-1.
       01 LOUD                     COMP-1.
       01 SEED                     COMP-1.
       01 CORNER-NO                PIC S9(9) COMP-5.
       01 OCTAVE                   PIC S9(9) COMP-5.
       LINKAGE SECTION.
       COPY SURFACE.
       COPY HANDED.
       COPY LIGHTS.
       01 SUN-COLOR.
          05 SUN-R                 COMP-1.
          05 SUN-G                 COMP-1.
          05 SUN-B                 COMP-1.
       01 COLOR-OUT.
          05 OUT-R                 COMP-1.
          05 OUT-G                 COMP-1.
          05 OUT-B                 COMP-1.
       PROCEDURE DIVISION USING SPOT FACING KIT TINT ON-SHAPE
                                SHAPE-FACING CORNERS-OFF COLOR-OUT.
       MAIN-LINE.
           COMPUTE PAINT-NO = KIT-PAINT + 0.5
           MOVE TINT-R TO R
           MOVE TINT-G TO G
           MOVE TINT-B TO B
           MOVE 0 TO GLOW AIR TOWNS
           IF PAINT-NO = 20
               COMPUTE OUT-R = R * (1.6 + KIT-GLOW)
               COMPUTE OUT-G = G * (1.6 + KIT-GLOW)
               COMPUTE OUT-B = B * (1.6 + KIT-GLOW)
               GOBACK
           END-IF
           MOVE FACING-X TO NX
           MOVE FACING-Y TO NY
           MOVE FACING-Z TO NZ
           IF PAINT-NO >= 10 AND PAINT-NO < 15
               MOVE ON-X TO NX
               MOVE ON-Y TO NY
               MOVE ON-Z TO NZ
               PERFORM PAINT-THE-BALL
           END-IF
           IF PAINT-NO = 15
               COMPUTE MAG = FUNCTION SQRT(ON-X ** 2 + ON-Z ** 2)
               COMPUTE HIGH = 0.55 + 0.25 * FUNCTION SIN(MAG * 31)
                            + 0.2 * FUNCTION SIN(MAG * 83)
               COMPUTE R = R * HIGH
               COMPUTE G = G * HIGH
               COMPUTE B = B * HIGH
           END-IF
           COMPUTE MAG = FUNCTION SQRT(NX ** 2 + NY ** 2 + NZ ** 2)
                       + 0.000001
           COMPUTE NX = NX / MAG
           COMPUTE NY = NY / MAG
           COMPUTE NZ = NZ / MAG
           COMPUTE MAG = FUNCTION SQRT(SPOT-X ** 2 + SPOT-Y ** 2
                                     + SPOT-Z ** 2) + 0.000001
           COMPUTE SX = 0 - SPOT-X / MAG
           COMPUTE SY = 0 - SPOT-Y / MAG
           COMPUTE SZ = 0 - SPOT-Z / MAG
           COMPUTE EX = EYE-X - SPOT-X
           COMPUTE EY = EYE-Y - SPOT-Y
           COMPUTE EZ = EYE-Z - SPOT-Z
           COMPUTE MAG = FUNCTION SQRT(EX ** 2 + EY ** 2 + EZ ** 2)
                       + 0.000001
           COMPUTE LIT = NX * SX + NY * SY + NZ * SZ
           COMPUTE RIM = 1 - FUNCTION MAX(0, (NX * EX + NY * EY
                                            + NZ * EZ) / MAG)
           IF PAINT-NO = 15
      *        A ring is thin: light on either side shows on both.
               MOVE 0.7 TO LIT
           END-IF
           IF PAINT-NO = 1
               COMPUTE GLOW = 0.12
           END-IF
           COMPUTE AIR = AIR * AIR-LIGHT * RIM ** 3
                       * FUNCTION MAX(0, FUNCTION MIN(1, LIT + 0.25))
           COMPUTE NIGHT = FUNCTION MAX(0, FUNCTION MIN(1,
                           0.15 - LIT * 4)) * TOWNS
           COMPUTE GLOW = GLOW + KIT-GLOW + DARK-SIDE
           COMPUTE LIT = FUNCTION MAX(0, LIT) * SUN-LIGHT
           COMPUTE OUT-R = R * (LIT * SUN-R + GLOW) + AIR * 0.35
                         + NIGHT * 1.5
           COMPUTE OUT-G = G * (LIT * SUN-G + GLOW) + AIR * 0.65
                         + NIGHT * 0.85
           COMPUTE OUT-B = B * (LIT * SUN-B + GLOW) + AIR * 1.2
                         + NIGHT * 0.32
           GOBACK.

       PAINT-THE-BALL.
           COMPUTE X = ON-X * FUNCTION COS(ON-AGE)
                     - ON-Z * FUNCTION SIN(ON-AGE)
           COMPUTE Z = ON-X * FUNCTION SIN(ON-AGE)
                     + ON-Z * FUNCTION COS(ON-AGE)
           MOVE ON-Y TO Y
           COMPUTE SEED = TINT-OWN * 7.3
           EVALUATE PAINT-NO
               WHEN 10
                   PERFORM ADD-UP-THE-NOISE
                   COMPUTE GLOW = 2.2 + HIGH * 3.2
               WHEN 11
                   PERFORM ADD-UP-THE-NOISE
                   PERFORM LIGHT-THE-TOWNS
                   COMPUTE HIGH = 0.35 + HIGH * 1.1
                   PERFORM SHADE-IT
               WHEN 12
                   COMPUTE Y = Y * 3
                   PERFORM ADD-UP-THE-NOISE
                   COMPUTE HIGH = 0.72 + 0.28 * FUNCTION SIN(ON-Y * 17
                                + HIGH * 5)
                   PERFORM SHADE-IT
                   MOVE 0.6 TO AIR
               WHEN 13
                   PERFORM ADD-UP-THE-NOISE
                   IF HIGH > 0.5
                       PERFORM LIGHT-THE-TOWNS
                   END-IF
                   PERFORM SEA-OR-LAND
                   MOVE 1.6 TO AIR
               WHEN OTHER
                   PERFORM ADD-UP-THE-NOISE
                   COMPUTE HIGH = 0.75 + HIGH * 0.45
                   PERFORM SHADE-IT
                   MOVE 0.7 TO AIR
           END-EVALUATE.

      * Towns: small points on a grid of the turned ball, more of them
      * the more people there are, and most where the land is right.
      * X, Y and Z are at the noise's finest by now, so they are
      * turned back to the ball's own size first.
       LIGHT-THE-TOWNS.
           IF KIT-FLASH > 0
               COMPUTE KX = X * 1.6
               COMPUTE KY = Y * 1.6
               COMPUTE KZ = Z * 1.6
               COMPUTE FX = KX - FUNCTION INTEGER(KX) - 0.5
               COMPUTE FY = KY - FUNCTION INTEGER(KY) - 0.5
               COMPUTE FZ = KZ - FUNCTION INTEGER(KZ) - 0.5
               COMPUTE A-SIDE = FUNCTION SIN(FUNCTION INTEGER(KX)
                              * 12.99 + FUNCTION INTEGER(KY) * 78.23
                              + FUNCTION INTEGER(KZ) * 37.72)
                              * 4375.85
               COMPUTE A-SIDE = A-SIDE - FUNCTION INTEGER(A-SIDE)
               IF A-SIDE < KIT-FLASH * 0.5
                   COMPUTE TOWNS = FUNCTION EXP(0 - (FX * FX + FY * FY
                                 + FZ * FZ) * 9) * 1.4
               END-IF
           END-IF.

       SHADE-IT.
           COMPUTE R = R * HIGH
           COMPUTE G = G * HIGH
           COMPUTE B = B * HIGH.

       SEA-OR-LAND.
           EVALUATE TRUE
               WHEN FUNCTION ABS(ON-Y) + HIGH * 0.25 > 1
                   MOVE 0.85 TO R
                   MOVE 0.9 TO G
                   MOVE 0.95 TO B
               WHEN HIGH > 0.52
                   COMPUTE R = 0.10 + (HIGH - 0.52) * 1.6
                   COMPUTE G = 0.24 + (HIGH - 0.52) * 0.8
                   COMPUTE B = 0.07 + (HIGH - 0.52) * 0.7
               WHEN OTHER
                   COMPUTE R = 0.01 + HIGH * 0.03
                   COMPUTE G = 0.04 + HIGH * 0.20
                   COMPUTE B = 0.14 + HIGH * 0.42
           END-EVALUATE.

      * Four octaves of value noise, from 0 to 1, in HIGH.
       ADD-UP-THE-NOISE.
           MOVE 0 TO HIGH
           MOVE 0.53 TO LOUD
           COMPUTE X = X * 2.3 + SEED
           COMPUTE Y = Y * 2.3 + 11
           COMPUTE Z = Z * 2.3 + 17
           PERFORM VARYING OCTAVE FROM 1 BY 1 UNTIL OCTAVE > 4
               PERFORM ONE-NOISE
               COMPUTE LOUD = LOUD * 0.5
               COMPUTE X = X * 2.03
               COMPUTE Y = Y * 2.03
               COMPUTE Z = Z * 2.03
           END-PERFORM.

       ONE-NOISE.
           COMPUTE KX = FUNCTION INTEGER(X)
           COMPUTE KY = FUNCTION INTEGER(Y)
           COMPUTE KZ = FUNCTION INTEGER(Z)
           COMPUTE FX = X - KX
           COMPUTE FY = Y - KY
           COMPUTE FZ = Z - KZ
           COMPUTE FX = FX * FX * (3 - 2 * FX)
           COMPUTE FY = FY * FY * (3 - 2 * FY)
           COMPUTE FZ = FZ * FZ * (3 - 2 * FZ)
           PERFORM VARYING CORNER-NO FROM 0 BY 1 UNTIL CORNER-NO > 7
               PERFORM ONE-CORNER
           END-PERFORM.

       ONE-CORNER.
           MOVE 0 TO A-SIDE
           MOVE LOUD TO PART
           IF FUNCTION MOD(CORNER-NO, 2) = 1
               ADD 12.99 TO A-SIDE
               COMPUTE PART = PART * FX
           ELSE
               COMPUTE PART = PART * (1 - FX)
           END-IF
           IF CORNER-NO = 2 OR CORNER-NO = 3 OR CORNER-NO > 5
               ADD 78.23 TO A-SIDE
               COMPUTE PART = PART * FY
           ELSE
               COMPUTE PART = PART * (1 - FY)
           END-IF
           IF CORNER-NO > 3
               ADD 37.72 TO A-SIDE
               COMPUTE PART = PART * FZ
           ELSE
               COMPUTE PART = PART * (1 - FZ)
           END-IF
           COMPUTE A-SIDE = FUNCTION SIN(KX * 12.99 + KY * 78.23
                          + KZ * 37.72 + A-SIDE) * 4375.85
           COMPUTE HIGH = HIGH + PART
                        * (A-SIDE - FUNCTION INTEGER(A-SIDE)).
