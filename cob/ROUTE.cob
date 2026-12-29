       IDENTIFICATION DIVISION.
       PROGRAM-ID. ROUTE.
      *----------------------------------------------------------------
      * The shortest way from FROM-STAR to TO-STAR along the lanes,
      * either way along each. STOP-TOTAL is how many stars are on it,
      * both ends counted, and 0 if there is no way. Every lane is
      * tried until a round finds nothing shorter (Bellman and Ford's).
      *----------------------------------------------------------------
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       78 STAR-TOTAL               VALUE 240.
       78 NO-WAY                   VALUE 1000000.
       LOCAL-STORAGE SECTION.
       01 N                        PIC S9(9) COMP-5.
       01 M                        PIC S9(9) COMP-5.
       01 K                        PIC S9(9) COMP-5.
       01 ROUND-NO                 PIC S9(9) COMP-5.
       01 CHANGES                  PIC S9(9) COMP-5.
       01 REACHED.
          05 REACH OCCURS 240 TIMES.
             10 REACH-FAR          COMP-1.
             10 CAME-FROM          PIC S9(9) COMP-5.
       LINKAGE SECTION.
       COPY STARS.
       01 FROM-STAR                PIC S9(9) COMP-5.
       01 TO-STAR                  PIC S9(9) COMP-5.
       01 ROUTE-FAR                COMP-1.
       01 STOP-TOTAL               PIC S9(9) COMP-5.
       01 STOPS.
          05 STOP-STAR             PIC S9(9) COMP-5
                                   OCCURS 240 TIMES.
       PROCEDURE DIVISION USING STAR-LANES FROM-STAR TO-STAR
           ROUTE-FAR STOP-TOTAL STOPS.
      * It is worked out from the far end, so that following CAME-FROM
      * from the near end lists the stops in the order they are met.
       FIND-THE-WAY.
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > STAR-TOTAL
               MOVE NO-WAY TO REACH-FAR(N)
               MOVE 0 TO CAME-FROM(N)
           END-PERFORM
           MOVE 0 TO REACH-FAR(TO-STAR)
           MOVE 1 TO CHANGES
           PERFORM VARYING ROUND-NO FROM 1 BY 1
                   UNTIL ROUND-NO > STAR-TOTAL OR CHANGES = 0
               MOVE 0 TO CHANGES
               PERFORM VARYING N FROM 1 BY 1 UNTIL N > STAR-TOTAL
                   PERFORM VARYING K FROM 1 BY 1 UNTIL K > 6
                       PERFORM TRY-A-LANE
                   END-PERFORM
               END-PERFORM
           END-PERFORM
           MOVE 0 TO STOP-TOTAL ROUTE-FAR
           IF REACH-FAR(FROM-STAR) < NO-WAY
               MOVE REACH-FAR(FROM-STAR) TO ROUTE-FAR
               MOVE FROM-STAR TO N
               PERFORM UNTIL N = 0 OR STOP-TOTAL >= STAR-TOTAL
                   ADD 1 TO STOP-TOTAL
                   MOVE N TO STOP-STAR(STOP-TOTAL)
                   MOVE CAME-FROM(N) TO N
               END-PERFORM
           END-IF
           GOBACK.

       TRY-A-LANE.
           MOVE STAR-NEXT(N, K) TO M
           IF REACH-FAR(N) + STAR-FAR(N, K) < REACH-FAR(M) - 0.0001
               COMPUTE REACH-FAR(M) = REACH-FAR(N) + STAR-FAR(N, K)
               MOVE N TO CAME-FROM(M)
               ADD 1 TO CHANGES
           END-IF
           IF REACH-FAR(M) + STAR-FAR(N, K) < REACH-FAR(N) - 0.0001
               COMPUTE REACH-FAR(N) = REACH-FAR(M) + STAR-FAR(N, K)
               MOVE M TO CAME-FROM(N)
               ADD 1 TO CHANGES
           END-IF.
