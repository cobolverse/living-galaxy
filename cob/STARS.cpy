      * STARS: the galaxy, as GALAXY makes it from a seed. Places are
      * in light years from the middle, Y up. STAR-NEXT is the six
      * nearest stars, nearest first, and STAR-YEARS how many years a
      * freighter takes to each.
       01 STARS.
          05 STAR OCCURS 240 TIMES.
             10 STAR-X             COMP-1.
             10 STAR-Y             COMP-1.
             10 STAR-Z             COMP-1.
             10 STAR-R             COMP-1.
             10 STAR-G             COMP-1.
             10 STAR-B             COMP-1.
             10 STAR-SIZE          COMP-1.
             10 STAR-CLASS         PIC S9(9) COMP-5.
             10 STAR-WORLDS        PIC S9(9) COMP-5.
       01 STAR-LANES.
          05 STAR-LANE OCCURS 240 TIMES.
             10 LANE OCCURS 6 TIMES.
                15 STAR-NEXT       PIC S9(9) COMP-5.
                15 STAR-YEARS      PIC S9(9) COMP-5.
                15 STAR-FAR        COMP-1.
       01 HOMES.
          05 HOME-STAR             PIC S9(9) COMP-5
                                   OCCURS 4 TIMES.
