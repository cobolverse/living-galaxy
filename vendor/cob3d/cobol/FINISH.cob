       IDENTIFICATION DIVISION.
       PROGRAM-ID. FINISH.
      *----------------------------------------------------------------
      * The film, for each pixel of the screen: the picture, its glow
      * near and far added back, the light rolled off as film does
      * (ACES), the colours of a lens apart at the corners, the
      * corners darker, and a little grain. Then what the moment
      * feels, as the page says: red creeping in from the edges with
      * HURT, white over all with FLASH, and dark with FADE below 1.
      * The paragraphs are FILM's: a page's own FINISH can COPY them
      * and feel more.
      *----------------------------------------------------------------
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      * Change these while it plays.
       01 GLOW-STRENGTH            COMP-1 VALUE 0.4.
          88 GLOW-STRENGTH-RANGE   VALUE 0 THRU 3.
       01 WIDE-GLOW                COMP-1 VALUE 0.32.
          88 WIDE-GLOW-RANGE       VALUE 0 THRU 3.
       01 VIGNETTE                 COMP-1 VALUE 0.4.
          88 VIGNETTE-RANGE        VALUE 0 THRU 1.
       01 GRAIN-AMOUNT             COMP-1 VALUE 0.025.
          88 GRAIN-AMOUNT-RANGE    VALUE 0 THRU 0.2.
       01 FRINGE                   COMP-1 VALUE 0.6.
          88 FRINGE-RANGE          VALUE 0 THRU 10.
       01 SCAN-LINES               COMP-1 VALUE 0.
          88 SCAN-LINES-RANGE      VALUE 0 THRU 0.5.
       LOCAL-STORAGE SECTION.
       COPY FILMWS.
       LINKAGE SECTION.
       01 FRAME.
          05 SCREEN-W              COMP-1.
          05 SCREEN-H              COMP-1.
       01 FEELING.
          05 CLOCK                 COMP-1.
          05 HURT                  COMP-1.
          05 FLASH                 COMP-1.
          05 FADE                  COMP-1.
       COPY PLATES.
       01 PIXEL.
          05 PIXEL-X               COMP-1.
          05 PIXEL-Y               COMP-1.
       01 COLOR-OUT.
          05 OUT-R                 COMP-1.
          05 OUT-G                 COMP-1.
          05 OUT-B                 COMP-1.
       PROCEDURE DIVISION USING FRAME FEELING PIXEL COLOR-OUT.
       MAIN-LINE.
           PERFORM TAKE-THE-PLATE
           PERFORM ADD-THE-GLOW
           PERFORM ADD-THE-WIDE-GLOW
           PERFORM FEEL-IT
           MOVE FADE TO EDGE-FADE
           PERFORM DEVELOP
           GOBACK.

      * Hurt: red creeps in from the edges. A flash: white over all.
       FEEL-IT.
           COMPUTE EDGE = FUNCTION MIN(1, FAR-OUT * 0.6) ** 1.5
                        * HURT
           COMPUTE C-R = C-R + EDGE * 1.6
           COMPUTE C-G = C-G * (1 - EDGE * 0.6)
           COMPUTE C-B = C-B * (1 - EDGE * 0.6)
           COMPUTE C-R = C-R + FLASH * 2
           COMPUTE C-G = C-G + FLASH * 1.9
           COMPUTE C-B = C-B + FLASH * 1.7.

       COPY FILM.
