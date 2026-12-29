       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORBITS.
      *----------------------------------------------------------------
      * Where every world is at ORBIT-CLOCK, in seconds: round the sun
      * at 0, 0, 0, or round its planet, which is before it in the
      * table.
      *----------------------------------------------------------------
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 N                        PIC S9(9) COMP-5.
       01 M                        PIC S9(9) COMP-5.
       01 ANGLE                    COMP-1.
       LINKAGE SECTION.
       01 ORBIT-CLOCK              COMP-1.
       COPY WORLDS.
       PROCEDURE DIVISION USING ORBIT-CLOCK WORLD-TOTAL WORLDS
           WORLD-PLACES.
       MOVE-THE-WORLDS.
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > WORLD-TOTAL
               COMPUTE ANGLE = WORLD-START(N)
                       + ORBIT-CLOCK / WORLD-YEAR(N) * 6.2831853
               COMPUTE WORLD-X(N) = WORLD-FAR(N) * FUNCTION SIN(ANGLE)
               MOVE 0 TO WORLD-Y(N)
               COMPUTE WORLD-Z(N) = WORLD-FAR(N) * FUNCTION COS(ANGLE)
               IF WORLD-ROUND(N) > 0
                   MOVE WORLD-ROUND(N) TO M
                   ADD WORLD-X(M) TO WORLD-X(N)
                   COMPUTE WORLD-Y(N) = WORLD-Y(M) + WORLD-FAR(N)
                           * 0.2 * FUNCTION SIN(ANGLE)
                   ADD WORLD-Z(M) TO WORLD-Z(N)
               END-IF
           END-PERFORM
           GOBACK.
