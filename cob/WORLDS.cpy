      * WORLDS: the planets and moons of one star, up to eight planets
      * and then up to eight moons. WORLD-KIND is the paint number
      * PLANET knows it by: 11 rock, 12 gas, 13 sea and land, 14 ice.
       01 WORLD-TOTAL              PIC S9(9) COMP-5.
       01 HOME-WORLD               PIC S9(9) COMP-5.
       01 WORLDS.
          05 WORLD OCCURS 16 TIMES.
             10 WORLD-KIND         PIC S9(9) COMP-5.
             10 WORLD-ROUND        PIC S9(9) COMP-5.
             10 WORLD-RING         PIC S9(9) COMP-5.
             10 WORLD-SIZE         COMP-1.
             10 WORLD-FAR          COMP-1.
             10 WORLD-YEAR         COMP-1.
             10 WORLD-DAY          COMP-1.
             10 WORLD-START        COMP-1.
             10 WORLD-R            COMP-1.
             10 WORLD-G            COMP-1.
             10 WORLD-B            COMP-1.
       01 WORLD-PLACES.
          05 WORLD-PLACE OCCURS 16 TIMES.
             10 WORLD-X            COMP-1.
             10 WORLD-Y            COMP-1.
             10 WORLD-Z            COMP-1.
