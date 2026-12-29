      * FILM: the paragraphs of the film, which FINISH PERFORMs, for
      * each pixel of the screen. COPY it at the end of the PROCEDURE
      * DIVISION, with FILMWS in LOCAL-STORAGE, FRAME (SCREEN-W, -H),
      * CLOCK, PIXEL and COLOR-OUT in LINKAGE, the pictures from
      * PLATES, and these in WORKING-STORAGE: GLOW-STRENGTH,
      * WIDE-GLOW, VIGNETTE, GRAIN-AMOUNT, FRINGE and SCAN-LINES.
      *
      * TAKE-THE-PLATE reads the picture, its red and blue a little
      * apart at the corners, as a cheap lens has them, into C-R, C-G
      * and C-B. ADD-THE-GLOW and ADD-THE-WIDE-GLOW add the glow near
      * and far. DEVELOP rolls the light off as film does (ACES),
      * darkens the corners by VIGNETTE, and all of it by EDGE-FADE
      * (1 for none), adds the grain and writes COLOR-OUT. A FINISH
      * of a page's own can do more between them, as FINISH's own
      * FEEL-IT does.
       TAKE-THE-PLATE.
           COMPUTE COL-NO = FUNCTION INTEGER(PIXEL-X) + 1
           COMPUTE ROW-NO = FUNCTION INTEGER(PIXEL-Y) + 1
           COMPUTE MID-X = PIXEL-X / SCREEN-W * 2 - 1
           COMPUTE MID-Y = PIXEL-Y / SCREEN-H * 2 - 1
           COMPUTE FAR-OUT = MID-X * MID-X + MID-Y * MID-Y
           COMPUTE SHIFT = FUNCTION INTEGER(FAR-OUT * FRINGE
                         * SCREEN-H / 720 + 0.5)
           IF MID-X < 0
               COMPUTE SHIFT = 0 - SHIFT
           END-IF
           MOVE PLATE-G(ROW-NO, COL-NO) TO C-G
           COMPUTE G-COL = FUNCTION MIN(COL-NO + SHIFT, SCREEN-W)
           COMPUTE G-COL = FUNCTION MAX(G-COL, 1)
           MOVE PLATE-R(ROW-NO, G-COL) TO C-R
           COMPUTE G-COL = FUNCTION MIN(COL-NO - SHIFT, SCREEN-W)
           COMPUTE G-COL = FUNCTION MAX(G-COL, 1)
           MOVE PLATE-B(ROW-NO, G-COL) TO C-B.

      * The glow is a quarter (and a sixteenth) of the size: blend the
      * four pixels round this one.
       ADD-THE-GLOW.
           COMPUTE GX = PIXEL-X / 4 - 0.5
           COMPUTE GY = PIXEL-Y / 4 - 0.5
           COMPUTE G-COL = FUNCTION INTEGER(GX)
           COMPUTE G-ROW = FUNCTION INTEGER(GY)
           COMPUTE FX = GX - G-COL
           COMPUTE FY = GY - G-ROW
           COMPUTE G-COL = FUNCTION MAX(G-COL, 0) + 1
           COMPUTE G-ROW = FUNCTION MAX(G-ROW, 0) + 1
           COMPUTE C-R = C-R + GLOW-STRENGTH * (
               (GLOW-R(G-ROW, G-COL) * (1 - FX)
                + GLOW-R(G-ROW, G-COL + 1) * FX) * (1 - FY)
             + (GLOW-R(G-ROW + 1, G-COL) * (1 - FX)
                + GLOW-R(G-ROW + 1, G-COL + 1) * FX) * FY)
           COMPUTE C-G = C-G + GLOW-STRENGTH * (
               (GLOW-G(G-ROW, G-COL) * (1 - FX)
                + GLOW-G(G-ROW, G-COL + 1) * FX) * (1 - FY)
             + (GLOW-G(G-ROW + 1, G-COL) * (1 - FX)
                + GLOW-G(G-ROW + 1, G-COL + 1) * FX) * FY)
           COMPUTE C-B = C-B + GLOW-STRENGTH * (
               (GLOW-B(G-ROW, G-COL) * (1 - FX)
                + GLOW-B(G-ROW, G-COL + 1) * FX) * (1 - FY)
             + (GLOW-B(G-ROW + 1, G-COL) * (1 - FX)
                + GLOW-B(G-ROW + 1, G-COL + 1) * FX) * FY).

       ADD-THE-WIDE-GLOW.
           COMPUTE GX = PIXEL-X / 16 - 0.5
           COMPUTE GY = PIXEL-Y / 16 - 0.5
           COMPUTE G-COL = FUNCTION INTEGER(GX)
           COMPUTE G-ROW = FUNCTION INTEGER(GY)
           COMPUTE FX = GX - G-COL
           COMPUTE FY = GY - G-ROW
           COMPUTE G-COL = FUNCTION MAX(G-COL, 0) + 1
           COMPUTE G-ROW = FUNCTION MAX(G-ROW, 0) + 1
           COMPUTE C-R = C-R + WIDE-GLOW * (
               (WIDE-R(G-ROW, G-COL) * (1 - FX)
                + WIDE-R(G-ROW, G-COL + 1) * FX) * (1 - FY)
             + (WIDE-R(G-ROW + 1, G-COL) * (1 - FX)
                + WIDE-R(G-ROW + 1, G-COL + 1) * FX) * FY)
           COMPUTE C-G = C-G + WIDE-GLOW * (
               (WIDE-G(G-ROW, G-COL) * (1 - FX)
                + WIDE-G(G-ROW, G-COL + 1) * FX) * (1 - FY)
             + (WIDE-G(G-ROW + 1, G-COL) * (1 - FX)
                + WIDE-G(G-ROW + 1, G-COL + 1) * FX) * FY)
           COMPUTE C-B = C-B + WIDE-GLOW * (
               (WIDE-B(G-ROW, G-COL) * (1 - FX)
                + WIDE-B(G-ROW, G-COL + 1) * FX) * (1 - FY)
             + (WIDE-B(G-ROW + 1, G-COL) * (1 - FX)
                + WIDE-B(G-ROW + 1, G-COL + 1) * FX) * FY).

      * The light rolled off (ACES, as Krzysztof Narkowicz fitted it),
      * the corners darker, scan lines if asked for, then the grain.
       DEVELOP.
           COMPUTE C-R = FUNCTION MAX(C-R, 0)
           COMPUTE C-G = FUNCTION MAX(C-G, 0)
           COMPUTE C-B = FUNCTION MAX(C-B, 0)
           COMPUTE C-R = C-R * (2.51 * C-R + 0.03)
                 / (C-R * (2.43 * C-R + 0.59) + 0.14)
           COMPUTE C-G = C-G * (2.51 * C-G + 0.03)
                 / (C-G * (2.43 * C-G + 0.59) + 0.14)
           COMPUTE C-B = C-B * (2.51 * C-B + 0.03)
                 / (C-B * (2.43 * C-B + 0.59) + 0.14)
           COMPUTE EDGE = (1 - VIGNETTE * FAR-OUT * 0.5) * EDGE-FADE
           COMPUTE LUCK = FUNCTION SIN(PIXEL-X * 12.9898
                 + PIXEL-Y * 78.233 + FUNCTION MOD(CLOCK, 7) * 37.719)
                 * 43758.5453
           COMPUTE LUCK = (LUCK - FUNCTION INTEGER(LUCK) - 0.5)
                        * GRAIN-AMOUNT
           COMPUTE GREY = 1 - SCAN-LINES * (0.5 + 0.5 * FUNCTION SIN(
                          PIXEL-Y * 3.14159))
           COMPUTE OUT-R = FUNCTION MAX(0, FUNCTION MIN(C-R, 1)
                         ** 0.4545 * EDGE * GREY + LUCK)
           COMPUTE OUT-G = FUNCTION MAX(0, FUNCTION MIN(C-G, 1)
                         ** 0.4545 * EDGE * GREY + LUCK)
           COMPUTE OUT-B = FUNCTION MAX(0, FUNCTION MIN(C-B, 1)
                         ** 0.4545 * EDGE * GREY + LUCK).
