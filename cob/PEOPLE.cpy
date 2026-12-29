      * PEOPLE: who lives where, and every ship on its way. PEOPLES
      * moves it all on by a year. People are counted in thousands.
       01 YEAR-NO                  PIC S9(9) COMP-5.
       01 LIFE-SEED                PIC S9(9) COMP-5.
       01 COLONIES.
          05 COLONY OCCURS 240 TIMES.
             10 HOUSE              PIC S9(9) COMP-5.
             10 PEOPLE             PIC S9(9) COMP-5.
             10 SINCE              PIC S9(9) COMP-5.
             10 VISITS             PIC S9(9) COMP-5.
       01 FLEET.
          05 SHIP OCCURS 160 TIMES.
      *        SHIP-LOAD: 0 no ship, 1 in port, 2 goods, 3 settlers
             10 SHIP-LOAD          PIC S9(9) COMP-5.
             10 SHIP-HOUSE         PIC S9(9) COMP-5.
             10 SHIP-FROM          PIC S9(9) COMP-5.
             10 SHIP-TO            PIC S9(9) COMP-5.
             10 SHIP-GONE          PIC S9(9) COMP-5.
             10 SHIP-NEEDS         PIC S9(9) COMP-5.
      * What happened this year, the first eight things of it.
       01 NEWS-TOTAL               PIC S9(9) COMP-5.
       01 NEWS.
          05 NEWS-ITEM OCCURS 8 TIMES.
      *        NEWS-KIND: 1 settled, 2 a flare emptied it, 3 founded
             10 NEWS-KIND          PIC S9(9) COMP-5.
             10 NEWS-STAR          PIC S9(9) COMP-5.
             10 NEWS-HOUSE         PIC S9(9) COMP-5.
