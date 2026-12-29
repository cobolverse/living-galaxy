# Living Galaxy

A galaxy you can fly through, in COBOL. **[Open it](https://cobolverse.github.io/living-galaxy/)**

![The galaxy, with the four houses' stars lit in their colours](site/card.jpg)

COBOL makes 240 stars from a number, runs the history of the four houses that settle them, finds the way from one star to
another, and works out the colour of every pixel. [cob3d](https://github.com/cobolverse/cob3d) draws the stars, worlds and
ships, and [cobgl](https://github.com/cobolverse/cobgl) draws the star map, the panels and the names, on one canvas.

- Click a star for who lives there, and travel to it. The ship takes the shortest way along the lanes.
- At a star, look round its worlds. Settled ones have lights on their night side.
- Ships carry goods and settlers whether you watch or not. Now and then a star flares, and its worlds are free again.
- The same number always makes the same galaxy: `?seed=1` is galaxy 1, and `?star=Tavetha` starts at that star.

| Do this | With |
|---|---|
| Turn, come closer | Drag, scroll or pinch |
| Choose | Click a star, a world, or a star on the map; `N` for a neighbour, `1` to `7` for a world |
| Travel to the chosen star, or leave its worlds | `Enter` |
| Map, fly, pace | `M`, `F`, `P` |
| Fly | `W` `A` `S` `D`, `Q` and `E`; `Esc` stops |

## The COBOL

| Program | What it does | Runs on |
|---|---|---|
| `cob/GALAXY.cob` | the stars, their names, the lanes and the four homes, from a seed | CPU |
| `cob/PEOPLES.cob` | one year: people, ships, settling, flares | CPU |
| `cob/ROUTE.cob` | the shortest way along the lanes | CPU |
| `cob/WORLDS.cob` | the planets and moons of a star | CPU |
| `cob/ORBITS.cob` | where they are now | CPU |
| `cob/FLIGHT.cob` | where a ship is on its way | CPU |
| `cob/PLANET.cob` | the surface of a star, a world, a ring or a ship | GPU |
| `cob/BACKDROP.cob` | the glow, arms and dust of the galaxy | GPU |

cobgl compiles the first six to JavaScript and the last two to GLSL, in the browser, when the page loads. GnuCOBOL compiles
all eight too, and the tests run the six there: for four galaxies, its stars, 1,200 years of history, routes and worlds
are the same as the page's.

## Run it

```sh
sh site/build.sh _site && python3 -m http.server -d _site    # then open http://localhost:8000
npm test                                                     # Node 22, gnucobol3 and glslang-tools
node site/check.mjs _site                                    # visits it in Chrome; needs playwright
```

There is nothing to install for the page itself. It needs a browser with WebGL 2.

## License

MIT. The fonts, Unbounded and IBM Plex Sans Condensed, are under the SIL Open Font License, in `site/fonts/`.
