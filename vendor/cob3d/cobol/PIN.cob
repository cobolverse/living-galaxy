       IDENTIFICATION DIVISION.
       PROGRAM-ID. PIN.
      *----------------------------------------------------------------
      * Where a point of the world is on the screen, on the CPU: the
      * same sum MESH does on the GPU, so that a label the page draws
      * over the scene stays on the thing it names. PINNED-X and -Y go
      * from -1 at the left and the bottom to 1 at the right and the
      * top, and PINNED-DEEP is how far ahead of the eye the point is:
      * 0 or less, and it is behind, where the other two mean nothing.
      *----------------------------------------------------------------
       DATA DIVISION.
       LINKAGE SECTION.
       01 POINT-IN.
          05 POINT-X               COMP-2.
          05 POINT-Y               COMP-2.
          05 POINT-Z               COMP-2.
       COPY GPU.
       01 PINNED.
          05 PINNED-X              COMP-2.
          05 PINNED-Y              COMP-2.
          05 PINNED-DEEP           COMP-2.
       PROCEDURE DIVISION USING POINT-IN VIEW PINNED.
       PIN-IT.
           MOVE 0 TO PINNED-X PINNED-Y
           COMPUTE PINNED-DEEP = VIEW-W(1) * POINT-X
                 + VIEW-W(2) * POINT-Y + VIEW-W(3) * POINT-Z + VIEW-W(4)
           IF PINNED-DEEP > 0
               COMPUTE PINNED-X = (VIEW-X(1) * POINT-X
                     + VIEW-X(2) * POINT-Y + VIEW-X(3) * POINT-Z
                     + VIEW-X(4)) / PINNED-DEEP
               COMPUTE PINNED-Y = (VIEW-Y(1) * POINT-X
                     + VIEW-Y(2) * POINT-Y + VIEW-Y(3) * POINT-Z
                     + VIEW-Y(4)) / PINNED-DEEP
           END-IF
           GOBACK.
