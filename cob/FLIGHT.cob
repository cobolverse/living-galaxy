       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLIGHT.
      *----------------------------------------------------------------
      * Where a ship is on its way from one place to another, and which
      * way it points. FLIGHT-DONE is 0 as it leaves and 1 as it
      * arrives; it goes over the top by FLIGHT-RISE, slowly at both
      * ends.
      *----------------------------------------------------------------
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 T                        COMP-1.
       01 ONE-LESS                 COMP-1.
       01 A-PART                   COMP-1.
       01 M-PART                   COMP-1.
       01 B-PART                   COMP-1.
       01 MAG                      COMP-1.
       01 MID-X                    COMP-1.
       01 MID-Y                    COMP-1.
       01 MID-Z                    COMP-1.
       LINKAGE SECTION.
       01 FLIGHT.
          05 LEFT-X                COMP-1.
          05 LEFT-Y                COMP-1.
          05 LEFT-Z                COMP-1.
          05 GOAL-X                COMP-1.
          05 GOAL-Y                COMP-1.
          05 GOAL-Z                COMP-1.
          05 FLIGHT-RISE           COMP-1.
          05 FLIGHT-DONE           COMP-1.
       01 FLYING.
          05 FLY-X                 COMP-1.
          05 FLY-Y                 COMP-1.
          05 FLY-Z                 COMP-1.
          05 HEAD-X                COMP-1.
          05 HEAD-Y                COMP-1.
          05 HEAD-Z                COMP-1.
       PROCEDURE DIVISION USING FLIGHT FLYING.
       FLY.
           COMPUTE T = FUNCTION MAX(0, FUNCTION MIN(1, FLIGHT-DONE))
           COMPUTE T = 0.35 * T + 0.65 * T * T * (3 - 2 * T)
           COMPUTE ONE-LESS = 1 - T
           COMPUTE MID-X = (LEFT-X + GOAL-X) / 2
           COMPUTE MID-Y = (LEFT-Y + GOAL-Y) / 2 + FLIGHT-RISE * 2
           COMPUTE MID-Z = (LEFT-Z + GOAL-Z) / 2
           COMPUTE A-PART = ONE-LESS * ONE-LESS
           COMPUTE M-PART = 2 * T * ONE-LESS
           COMPUTE B-PART = T * T
           COMPUTE FLY-X = LEFT-X * A-PART + MID-X * M-PART
                         + GOAL-X * B-PART
           COMPUTE FLY-Y = LEFT-Y * A-PART + MID-Y * M-PART
                         + GOAL-Y * B-PART
           COMPUTE FLY-Z = LEFT-Z * A-PART + MID-Z * M-PART
                         + GOAL-Z * B-PART
           COMPUTE HEAD-X = ONE-LESS * (MID-X - LEFT-X)
                          + T * (GOAL-X - MID-X)
           COMPUTE HEAD-Y = ONE-LESS * (MID-Y - LEFT-Y)
                          + T * (GOAL-Y - MID-Y)
           COMPUTE HEAD-Z = ONE-LESS * (MID-Z - LEFT-Z)
                          + T * (GOAL-Z - MID-Z)
           COMPUTE MAG = FUNCTION SQRT(HEAD-X ** 2 + HEAD-Y ** 2
                                     + HEAD-Z ** 2) + 0.000001
           COMPUTE HEAD-X = HEAD-X / MAG
           COMPUTE HEAD-Y = HEAD-Y / MAG
           COMPUTE HEAD-Z = HEAD-Z / MAG
           GOBACK.
