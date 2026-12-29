      * FLARES: the shapes a glow's light can take, one paragraph to a
      * kind, for FLARE and for any pixel program of a page's own that
      * draws GLOWS. Each reads QUAD-U and QUAD-V (from -1 to 1 across
      * the glow's square), FAR-OUT (their squares added) and the
      * MANNER, and leaves how bright it is in LIGHT and how white in
      * WHITE. COPY it at the end of the PROCEDURE DIVISION, with
      * FLARESWS in LOCAL-STORAGE and SPARKLE in LINKAGE.
       A-SPARK.
           COMPUTE LIGHT = FUNCTION MAX(0, 1 - FAR-OUT)
           COMPUTE LIGHT = LIGHT * LIGHT * (1 - MANNER-LIFE * 0.5)
           COMPUTE WHITE = FUNCTION MAX(0, 1 - FAR-OUT * 5)
                         * (1 - MANNER-LIFE).

      * Bright along its middle, white at its heart, fading at its tail.
       A-SHOT.
           COMPUTE ALONG = 1 - QUAD-U * QUAD-U
           COMPUTE CORE = FUNCTION EXP(0 - QUAD-V * QUAD-V * 7)
           COMPUTE LIGHT = CORE * ALONG * (0.3 + 0.7 * (QUAD-U + 1)
                         / 2)
           COMPUTE WHITE = FUNCTION EXP(0 - QUAD-V * QUAD-V * 30)
                         * ALONG.

      * A ring that grows as the glow ages, and thins as it goes.
       A-RING.
           COMPUTE FAR-OUT = FUNCTION SQRT(FAR-OUT)
           COMPUTE ALONG = FAR-OUT - (0.25 + MANNER-LIFE * 0.7)
           COMPUTE LIGHT = FUNCTION EXP(0 - ALONG * ALONG * 140)
                         * FUNCTION MAX(0, 1 - MANNER-LIFE) ** 1.5
           MOVE 0.3 TO WHITE.

       A-TWINKLE.
           COMPUTE LIGHT = FUNCTION EXP(0 - FUNCTION ABS(QUAD-U) * 9
                         - QUAD-V * QUAD-V * 140)
                         + FUNCTION EXP(0 - FUNCTION ABS(QUAD-V) * 9
                         - QUAD-U * QUAD-U * 140)
                         + FUNCTION MAX(0, 1 - FAR-OUT * 3) ** 2
           COMPUTE WHITE = FUNCTION MAX(0, 1 - FAR-OUT * 8).

       A-BALL.
           COMPUTE LIGHT = FUNCTION EXP(0 - FAR-OUT * 6) * 0.7
                         + FUNCTION MAX(0, 1 - FAR-OUT * 5) ** 2 * 1.6
           COMPUTE WHITE = FUNCTION MAX(0, 1 - FAR-OUT * 14) * 0.7.

      * Engine fire: hottest at the nozzle (u = -1), blue then gone.
       A-FLAME.
           COMPUTE ALONG = (QUAD-U + 1) / 2
           COMPUTE CORE = FUNCTION EXP(0 - QUAD-V * QUAD-V * 6
                        * (1 + ALONG * 3))
           COMPUTE LIGHT = CORE * (1 - ALONG) ** 1.6
           COMPUTE WHITE = CORE * FUNCTION MAX(0, 0.4 - ALONG) * 2.

      * A ring round something chosen, or a house's world. Its own
      * number makes it breathe.
       A-HALO.
           COMPUTE FAR-OUT = FUNCTION SQRT(FAR-OUT)
           COMPUTE ALONG = FAR-OUT - 0.8
           COMPUTE LIGHT = FUNCTION EXP(0 - ALONG * ALONG * 900)
                         + FUNCTION EXP(0 - ALONG * ALONG * 60) * 0.25
           COMPUTE LIGHT = LIGHT * (0.8 + 0.2 * FUNCTION SIN(
                           MANNER-OWN * 6.283 + MANNER-LIFE * 6.283))
           MOVE 0.15 TO WHITE.

      * A lane: soft across, even along. With a life, it runs in
      * dashes that move, to show a route.
       A-LANE.
           COMPUTE CORE = FUNCTION EXP(0 - QUAD-V * QUAD-V * 5)
           COMPUTE U-POWER = QUAD-U * QUAD-U
           COMPUTE U-POWER = U-POWER * U-POWER
           COMPUTE ALONG = 1 - U-POWER * U-POWER
           COMPUTE LIGHT = CORE * ALONG
           IF MANNER-OWN > 0
               COMPUTE ALONG = (QUAD-U + 1) * MANNER-LONG * 0.18
                             - MANNER-LIFE
               COMPUTE ALONG = ALONG - FUNCTION INTEGER(ALONG)
               IF ALONG > 0.55
                   COMPUTE LIGHT = LIGHT * 0.15
               END-IF
           END-IF
           COMPUTE WHITE = FUNCTION EXP(0 - QUAD-V * QUAD-V * 40)
                         * 0.3.

      * A beam from a gun to its target, bright all along.
       A-BEAM.
           COMPUTE U-POWER = QUAD-U * QUAD-U
           COMPUTE U-POWER = U-POWER * U-POWER
           COMPUTE U-POWER = U-POWER * U-POWER
           COMPUTE ALONG = 1 - U-POWER * U-POWER
           COMPUTE CORE = FUNCTION EXP(0 - QUAD-V * QUAD-V * 9)
           COMPUTE LIGHT = CORE * ALONG * (1 - MANNER-LIFE)
           COMPUTE WHITE = FUNCTION EXP(0 - QUAD-V * QUAD-V * 60)
                         * ALONG.

      * Dust: wide, soft, and never white.
       A-CLOUD.
           COMPUTE LIGHT = FUNCTION EXP(0 - FAR-OUT * 3.2)
                         * FUNCTION MAX(0, 1 - FAR-OUT)
           MOVE 0 TO WHITE.

      * A star in the galaxy: a white-hot point in a halo of its own
      * colour, and two faint spikes.
       A-STAR.
           COMPUTE LIGHT = FUNCTION EXP(0 - FAR-OUT * 60) * 3
                         + FUNCTION EXP(0 - FAR-OUT * 7) * 0.45
                         + (FUNCTION EXP(0 - FUNCTION ABS(QUAD-U) * 14
                         - QUAD-V * QUAD-V * 900)
                         + FUNCTION EXP(0 - FUNCTION ABS(QUAD-V) * 14
                         - QUAD-U * QUAD-U * 900)) * 0.6
           COMPUTE LIGHT = LIGHT * FUNCTION MAX(0, 1 - FAR-OUT)
           COMPUTE WHITE = FUNCTION EXP(0 - FAR-OUT * 90).

      * Steam: soft, white, thinning as it rises and ages.
       A-PUFF.
           COMPUTE LIGHT = FUNCTION EXP(0 - FAR-OUT * 2.5)
                         * FUNCTION MAX(0, 1 - FAR-OUT)
                         * FUNCTION MAX(0, 1 - MANNER-LIFE)
           MOVE 0.6 TO WHITE.
