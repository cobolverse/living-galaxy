       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLARE.
      *----------------------------------------------------------------
      * The light of one glow, for each pixel of its square: added to
      * what is behind it. A kind says what shape the light takes, and
      * each is a paragraph of FLARES (cob3d's GLOW kinds, by name).
      *   1 a soft spark          2 a line of light
      *   3 a ring that grows     4 a twinkle, a cross
      *   5 a ball of light       6 a flame
      *   7 a thin ring that stays 8 a lane, which can run dashed
      *   9 a beam, all its length 10 a pool of light, soft and wide
      *  11 a hot point in a halo 12 a puff of steam
      *----------------------------------------------------------------
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BRIGHTNESS               COMP-1 VALUE 1.
          88 BRIGHTNESS-RANGE      VALUE 0 THRU 4.
       LOCAL-STORAGE SECTION.
       01 KIND-NO                  PIC S9(4) COMP-5.
       COPY FLARESWS.
       LINKAGE SECTION.
       COPY SPARKLE.
       01 COLOR-OUT.
          05 OUT-R                 COMP-1.
          05 OUT-G                 COMP-1.
          05 OUT-B                 COMP-1.
          05 OUT-A                 COMP-1.
       PROCEDURE DIVISION USING QUAD INK MANNER COLOR-OUT.
       MAIN-LINE.
           COMPUTE KIND-NO = MANNER-KIND + 0.5
           COMPUTE FAR-OUT = QUAD-U * QUAD-U + QUAD-V * QUAD-V
           MOVE 0 TO WHITE
           EVALUATE KIND-NO
               WHEN 2 PERFORM A-SHOT
               WHEN 3 PERFORM A-RING
               WHEN 4 PERFORM A-TWINKLE
               WHEN 5 PERFORM A-BALL
               WHEN 6 PERFORM A-FLAME
               WHEN 7 PERFORM A-HALO
               WHEN 8 PERFORM A-LANE
               WHEN 9 PERFORM A-BEAM
               WHEN 10 PERFORM A-CLOUD
               WHEN 11 PERFORM A-STAR
               WHEN 12 PERFORM A-PUFF
               WHEN OTHER PERFORM A-SPARK
           END-EVALUATE
           COMPUTE LIGHT = LIGHT * INK-POWER * BRIGHTNESS
           COMPUTE OUT-R = (INK-R + (1 - INK-R) * WHITE) * LIGHT
           COMPUTE OUT-G = (INK-G + (1 - INK-G) * WHITE) * LIGHT
           COMPUTE OUT-B = (INK-B + (1 - INK-B) * WHITE) * LIGHT
           MOVE 1 TO OUT-A
           GOBACK.

       COPY FLARES.
