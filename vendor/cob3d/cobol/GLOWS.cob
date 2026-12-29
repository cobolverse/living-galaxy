       IDENTIFICATION DIVISION.
       PROGRAM-ID. GLOWS.
      *----------------------------------------------------------------
      * Everything that is only light: sparks, shots, engine fire,
      * rings, lamps, steam. Each is a square of two triangles, CALLed
      * six times for each glow, that faces the eye, or lies flat on
      * the ground (GK-SPARE 1); a shot is stretched along the way it
      * goes (GW-LONG longer than its size). The page fills one row of
      * the GLOW- tables for each glow (cob3d's createGlows does), and
      * a row whose kind is 0 folds to nothing. GLOWTABLE, which cob3d
      * writes, says how many rows there are. FLARE colours them.
      *----------------------------------------------------------------
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 GLOW-NO                  PIC S9(9) COMP-5.
       01 CORNER                   PIC S9(9) COMP-5.
       01 AT-IN.
          05 AT-X                  COMP-1.
          05 AT-Y                  COMP-1.
          05 AT-Z                  COMP-1.
          05 AT-SIZE               COMP-1.
       01 WAY-IN.
          05 WAY-X                 COMP-1.
          05 WAY-Y                 COMP-1.
          05 WAY-Z                 COMP-1.
          05 WAY-LONG              COMP-1.
       01 KIND-IN.
          05 KI-KIND               COMP-1.
          05 KI-LIFE               COMP-1.
          05 KI-OWN                COMP-1.
          05 KI-SPARE              COMP-1.
       01 EYE-WAY.
          05 EW-X                  COMP-1.
          05 EW-Y                  COMP-1.
          05 EW-Z                  COMP-1.
       01 WIDE-WAY.
          05 WD-X                  COMP-1.
          05 WD-Y                  COMP-1.
          05 WD-Z                  COMP-1.
       01 MAG                      COMP-1.
       01 C                        COMP-1.
       01 S                        COMP-1.
       01 U                        COMP-1.
       01 V                        COMP-1.
       01 COLUMN-1.
          05 M1-X                  COMP-1.
          05 M1-Y                  COMP-1.
          05 M1-Z                  COMP-1.
          05 M1-W                  COMP-1.
       01 COLUMN-2.
          05 M2-X                  COMP-1.
          05 M2-Y                  COMP-1.
          05 M2-Z                  COMP-1.
          05 M2-W                  COMP-1.
       01 COLUMN-3.
          05 M3-X                  COMP-1.
          05 M3-Y                  COMP-1.
          05 M3-Z                  COMP-1.
          05 M3-W                  COMP-1.
       01 COLUMN-4.
          05 M4-X                  COMP-1.
          05 M4-Y                  COMP-1.
          05 M4-Z                  COMP-1.
          05 M4-W                  COMP-1.
       01 SPOT.
          05 SPOT-X                COMP-1.
          05 SPOT-Y                COMP-1.
          05 SPOT-Z                COMP-1.
       LINKAGE SECTION.
       01 VERTEX.
          05 VERTEX-NO             PIC S9(9) COMP-5.
          05 INSTANCE-NO           PIC S9(9) COMP-5.
       COPY GLOWTABLE.
       COPY GPU.
       COPY LOOK.
       COPY LIGHTS.
       01 PLACE.
          05 CLIP-X                COMP-1.
          05 CLIP-Y                COMP-1.
          05 CLIP-Z                COMP-1.
          05 CLIP-W                COMP-1.
       COPY SPARKLE.
       PROCEDURE DIVISION USING VERTEX PLACE QUAD INK MANNER.
       MAKE-THE-GLOW.
           COMPUTE GLOW-NO = INSTANCE-NO + 1
           MOVE GLOW-KIND(GLOW-NO) TO KIND-IN
           IF KI-KIND < 0.5
               MOVE 2 TO CLIP-X CLIP-Y CLIP-Z
               MOVE 1 TO CLIP-W
               GOBACK
           END-IF
           MOVE GLOW-PLACE(GLOW-NO) TO AT-IN
           MOVE GLOW-WAY(GLOW-NO) TO WAY-IN
           MOVE GLOW-INK(GLOW-NO) TO INK
           COMPUTE CORNER = FUNCTION MOD(VERTEX-NO, 6)
           EVALUATE CORNER
               WHEN 0 MOVE -1 TO U MOVE -1 TO V
               WHEN 1 MOVE 1 TO U MOVE -1 TO V
               WHEN 2 MOVE 1 TO U MOVE 1 TO V
               WHEN 3 MOVE -1 TO U MOVE -1 TO V
               WHEN 4 MOVE 1 TO U MOVE 1 TO V
               WHEN OTHER MOVE -1 TO U MOVE 1 TO V
           END-EVALUATE
           MOVE U TO QUAD-U
           MOVE V TO QUAD-V
           MOVE KI-KIND TO MANNER-KIND
           MOVE KI-LIFE TO MANNER-LIFE
           MOVE KI-OWN TO MANNER-OWN
           MOVE 1 TO MANNER-LONG
           EVALUATE TRUE
               WHEN KI-SPARE > 0.5
                   PERFORM LIE-FLAT
               WHEN WAY-LONG > AT-SIZE
                   PERFORM STRETCH-ALONG
               WHEN OTHER
                   PERFORM FACE-THE-EYE
           END-EVALUATE
           PERFORM ONTO-THE-SCREEN
           GOBACK.

      * A square that faces the eye, turned by its own number.
       FACE-THE-EYE.
           COMPUTE C = FUNCTION COS(KI-OWN * 6.283)
           COMPUTE S = FUNCTION SIN(KI-OWN * 6.283)
           COMPUTE SPOT-X = AT-X + ((U * C - V * S) * SIDE-X
                          + (U * S + V * C) * OVER-X) * AT-SIZE
           COMPUTE SPOT-Y = AT-Y + ((U * C - V * S) * SIDE-Y
                          + (U * S + V * C) * OVER-Y) * AT-SIZE
           COMPUTE SPOT-Z = AT-Z + ((U * C - V * S) * SIDE-Z
                          + (U * S + V * C) * OVER-Z) * AT-SIZE.

      * Flat on the ground, a little above it: a pool of light.
       LIE-FLAT.
           COMPUTE SPOT-X = AT-X + U * AT-SIZE
           COMPUTE SPOT-Y = AT-Y
           COMPUTE SPOT-Z = AT-Z + V * AT-SIZE.

      * Along the way it flies, as long as WAY-LONG, and as wide as
      * its size across that and the way to the eye.
       STRETCH-ALONG.
           COMPUTE EW-X = EYE-X - AT-X
           COMPUTE EW-Y = EYE-Y - AT-Y
           COMPUTE EW-Z = EYE-Z - AT-Z
           COMPUTE WD-X = WAY-Y * EW-Z - WAY-Z * EW-Y
           COMPUTE WD-Y = WAY-Z * EW-X - WAY-X * EW-Z
           COMPUTE WD-Z = WAY-X * EW-Y - WAY-Y * EW-X
           COMPUTE MAG = FUNCTION SQRT(WD-X ** 2 + WD-Y ** 2
                                      + WD-Z ** 2)
           IF MAG < 0.0001
               MOVE SIDE-X TO WD-X
               MOVE SIDE-Y TO WD-Y
               MOVE SIDE-Z TO WD-Z
           ELSE
               COMPUTE WD-X = WD-X / MAG
               COMPUTE WD-Y = WD-Y / MAG
               COMPUTE WD-Z = WD-Z / MAG
           END-IF
           COMPUTE MANNER-LONG = WAY-LONG / AT-SIZE
           COMPUTE SPOT-X = AT-X + WAY-X * U * WAY-LONG
                          + WD-X * V * AT-SIZE
           COMPUTE SPOT-Y = AT-Y + WAY-Y * U * WAY-LONG
                          + WD-Y * V * AT-SIZE
           COMPUTE SPOT-Z = AT-Z + WAY-Z * U * WAY-LONG
                          + WD-Z * V * AT-SIZE.

       ONTO-THE-SCREEN.
           MOVE VIEW-COLUMN(1) TO COLUMN-1
           MOVE VIEW-COLUMN(2) TO COLUMN-2
           MOVE VIEW-COLUMN(3) TO COLUMN-3
           MOVE VIEW-COLUMN(4) TO COLUMN-4
           COMPUTE CLIP-X = M1-X * SPOT-X + M2-X * SPOT-Y
                          + M3-X * SPOT-Z + M4-X
           COMPUTE CLIP-Y = M1-Y * SPOT-X + M2-Y * SPOT-Y
                          + M3-Y * SPOT-Z + M4-Y
           COMPUTE CLIP-Z = M1-Z * SPOT-X + M2-Z * SPOT-Y
                          + M3-Z * SPOT-Z + M4-Z
           COMPUTE CLIP-W = M1-W * SPOT-X + M2-W * SPOT-Y
                          + M3-W * SPOT-Z + M4-W.
