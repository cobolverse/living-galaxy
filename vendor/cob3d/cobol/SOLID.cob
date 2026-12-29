       IDENTIFICATION DIVISION.
       PROGRAM-ID. SOLID.
      *----------------------------------------------------------------
      * A plain material for the actors of CAST, one CALL for each
      * pixel, for a page that has not yet written its own. The
      * actor's TINT is its colour, and the paint number of each
      * corner of the shape says what the surface is made of:
      *   0, 1 paint            2 bright metal       3 stone or wood
      *   4 a lamp, which glows 5 gloss              6 dark steel
      * A shape's shade darkens a face (light it cannot reach), FLASH
      * makes it white for a moment, as a hit does, and GLOW makes it
      * give off its own colour. cob3d's LIGHTING lights it by every
      * light, and the first light, the sun, is held back where SHADOW
      * says something is in its way. With the film after it, the film
      * is left to FINISH, so a lamp can be far brighter than white.
      *----------------------------------------------------------------
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY AMBIENT.
       COPY FILMED.
       01 LAMP-POWER               COMP-1 VALUE 3.
          88 LAMP-POWER-RANGE      VALUE 0 THRU 12.
       01 FLASH-POWER              COMP-1 VALUE 2.
          88 FLASH-POWER-RANGE     VALUE 0 THRU 8.
       01 SHADOW-BIAS              COMP-1 VALUE 0.0016.
       LOCAL-STORAGE SECTION.
       COPY SHADING.
       COPY SHADOWWS.
       01 PAINT-NO                 PIC S9(4) COMP-5.
       LINKAGE SECTION.
       COPY SURFACE.
       COPY HANDED.
       COPY LIGHTS.
       COPY SUNLIGHT.
       COPY SUNPIC.
       01 FRAME.
          05 SCREEN-W              COMP-1.
          05 SCREEN-H              COMP-1.
       01 COLOR-OUT.
          05 OUT-R                 COMP-1.
          05 OUT-G                 COMP-1.
          05 OUT-B                 COMP-1.
       PROCEDURE DIVISION USING SPOT FACING KIT TINT ON-SHAPE
                                SHAPE-FACING CORNERS-OFF COLOR-OUT.
       MAIN-LINE.
           COMPUTE MAG = FUNCTION SQRT(FACING-X ** 2 + FACING-Y ** 2
                                      + FACING-Z ** 2) + 0.000001
           COMPUTE SN-X = FACING-X / MAG
           COMPUTE SN-Y = FACING-Y / MAG
           COMPUTE SN-Z = FACING-Z / MAG
           COMPUTE PAINT-NO = KIT-PAINT + 0.5
           MOVE TINT-R TO ALBEDO-R
           MOVE TINT-G TO ALBEDO-G
           MOVE TINT-B TO ALBEDO-B
           MOVE 0 TO METALNESS
           MOVE 0.55 TO ROUGHNESS
           MOVE 0 TO GLOW-R GLOW-G GLOW-B
           COMPUTE OCCLUSION = FUNCTION MAX(0, FUNCTION MIN(1,
                               KIT-SHADE))
           EVALUATE PAINT-NO
               WHEN 2
                   MOVE 1 TO METALNESS
                   MOVE 0.3 TO ROUGHNESS
               WHEN 3
                   MOVE 0.92 TO ROUGHNESS
               WHEN 4
                   COMPUTE GLOW-R = TINT-R * LAMP-POWER
                   COMPUTE GLOW-G = TINT-G * LAMP-POWER
                   COMPUTE GLOW-B = TINT-B * LAMP-POWER
               WHEN 5
                   MOVE 0.12 TO ROUGHNESS
               WHEN 6
                   COMPUTE ALBEDO-R = 0.1 + TINT-R * 0.15
                   COMPUTE ALBEDO-G = 0.1 + TINT-G * 0.15
                   COMPUTE ALBEDO-B = 0.11 + TINT-B * 0.15
                   MOVE 1 TO METALNESS
                   MOVE 0.45 TO ROUGHNESS
               WHEN OTHER
                   CONTINUE
           END-EVALUATE
           COMPUTE GLOW-R = GLOW-R + TINT-R * KIT-GLOW * LAMP-POWER
                          + KIT-FLASH * FLASH-POWER
           COMPUTE GLOW-G = GLOW-G + TINT-G * KIT-GLOW * LAMP-POWER
                          + KIT-FLASH * FLASH-POWER
           COMPUTE GLOW-B = GLOW-B + TINT-B * KIT-GLOW * LAMP-POWER
                          + KIT-FLASH * FLASH-POWER
           PERFORM FIND-THE-SHADOW
           PERFORM LIGHT-THE-SURFACE
           IF FILM-AFTER = 0
               PERFORM DEVELOP-THE-FILM
           END-IF
           MOVE SHADE-R TO OUT-R
           MOVE SHADE-G TO OUT-G
           MOVE SHADE-B TO OUT-B
           GOBACK.

      * The sun, the first light, reaches as much as SHADOW says.
       TAKE-THIS-LIGHT.
           MOVE LIGHT-COLOR(LIGHT-NO) TO THIS-COLOR
           IF LIGHT-NO = 1
               COMPUTE LC-R = LC-R * SUN-LIT
               COMPUTE LC-G = LC-G * SUN-LIT
               COMPUTE LC-B = LC-B * SUN-LIT
           END-IF.

       COPY SHADOW.
       COPY LIGHTING REPLACING ==PERFORM DEVELOP-THE-FILM== BY
                               ==CONTINUE==
                               ==MOVE LIGHT-COLOR(LIGHT-NO) TO
                               THIS-COLOR== BY
                               ==PERFORM TAKE-THIS-LIGHT==.
