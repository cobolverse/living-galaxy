// node site/check.mjs _site
// Opens the built site in Chrome on its software GPU, at desktop and phone size, and does what a visitor does: choose a
// star, travel to it, choose a world, come back, open the map, find a star by name and fly. It fails on a script error, a
// failed request or a step that doesn't happen. SHOTS=dir keeps screenshots. ANGLE=d3d11-warp draws through Direct3D 11
// (Windows only), and MUST_BE=text fails unless the renderer's name has it.
import { createServer } from 'node:http';
import { readFile, mkdir, appendFile } from 'node:fs/promises';
import { createRequire } from 'node:module';
import { join, extname, normalize } from 'node:path';
import assert from 'node:assert/strict';

const require = createRequire(import.meta.url), dir = process.argv[2] || '_site', SHOTS = process.env.SHOTS || 'shots';
const TYPES = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript', '.css': 'text/css', '.cob': 'text/plain', '.cpy': 'text/plain', '.woff2': 'font/woff2', '.jpg': 'image/jpeg' };
let chromium, options = {};
try { ({ chromium } = require('playwright')); } catch { ({ chromium } = require('playwright-core')); options = { channel: 'chrome' }; }
await mkdir(SHOTS, { recursive: true });
const server = createServer(async (req, res) => {
  let path = decodeURIComponent(new URL(req.url, 'http://x').pathname);
  if (path.endsWith('/')) path += 'index.html';
  let body;
  try { body = await readFile(join(dir, normalize(path))); } catch { res.writeHead(404).end(); return; }
  res.writeHead(200, { 'content-type': TYPES[extname(path)] || 'application/octet-stream' }).end(body);
}).listen(0);
const url = `http://localhost:${server.address().port}/`, angle = process.env.ANGLE || 'swiftshader', wait = angle === 'swiftshader' ? 60_000 : 240_000;
const browser = await chromium.launch({ ...options, args: ['--use-gl=angle', `--use-angle=${angle}`, '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
let failed = 0; const notes = [];

async function visit(name, viewport, path, steps) {
  const page = await browser.newPage({ viewport }), problems = [];
  page.on('pageerror', e => problems.push(`script error: ${e.stack}`));
  page.on('console', m => m.type() === 'error' && problems.push(`console: ${m.text()}`));
  page.on('response', r => r.status() >= 400 && problems.push(`${r.status()} ${r.url()}`));
  try {
    await page.goto(url + path);
    await page.waitForFunction(() => window.galaxy || window.cob3dError, null, { timeout: 600_000 });
    const bad = await page.evaluate(() => window.cob3dError ?? null); if (bad) throw new Error(bad);
    if (process.env.MUST_BE) {
      const renderer = await page.evaluate(() => { const gl = window.cob3d.gl, d = gl.getExtension('WEBGL_debug_renderer_info'); return d ? gl.getParameter(d.UNMASKED_RENDERER_WEBGL) : gl.getParameter(gl.RENDERER); });
      assert.match(renderer, new RegExp(process.env.MUST_BE, 'i'));
    }
    await steps(page);
    assert.ok(!await page.evaluate(() => document.documentElement.scrollWidth > innerWidth + 1), 'the page scrolls sideways');
    assert.deepEqual(problems, []);
    console.log(`ok ${name}`);
  } catch (e) {
    failed++; console.log(`not ok ${name}: ${e.stack}`); for (const p of problems) console.log(`  ${p}`);
    await picture(page, `${name.replace(/\W+/g, '-')}-failed`).catch(() => {});
  }
  await page.close();
}
/** A screenshot. The loop rests meanwhile: a slow software GPU with frames still queued leaves Chrome no turn to take one. */
async function picture(page, as) {
  const on = await page.evaluate(() => { const s = window.galaxy, on = s?.loop?.running; if (on) { s.loop.stop(); window.cob3d.stage.read(); } return on; });
  await page.screenshot({ path: join(SHOTS, `${as}.png`), timeout: wait });
  if (on) await page.evaluate(() => window.galaxy.loop.start());
}
/** How bright the picture is, drawn and read in one task. */
const look = page => page.evaluate(() => {
  const s = window.galaxy, on = s.loop?.running; s.loop?.stop(); s.draw({ seconds: 9, step: 0 });
  const px = window.cob3d.stage.read(), n = px.length / 4; let sum = 0, bright = 0;
  for (let i = 0; i < n; i++) { const v = px[i * 4] + px[i * 4 + 1] + px[i * 4 + 2]; sum += v; if (v > 1.5) bright++; }
  if (on) s.loop.start();
  return { mean: sum / n / 3, bright: bright / n };
});

for (const [name, viewport] of [['desktop', { width: 1280, height: 800 }], ['phone', { width: 390, height: 844 }]]) {
  await visit(`a visit on a ${name}`, viewport, '', async page => {
    const until = (f, arg) => page.waitForFunction(f, arg, { timeout: wait }), shot = as => picture(page, `${name}-${as}`);
    const click = async at => { assert.ok(at, 'there is nothing there to click'); await page.mouse.move(...at); await page.mouse.down(); await page.mouse.up(); };
    // The middle of what the overlay says is `id`. Two places can have one (the small map and its button), so it is the lowest.
    const region = id => page.evaluate(id => {
      const { ink } = window.galaxy, [w, h] = window.cob3d.size, is = (x, y) => ink.at(x, y) === id;
      for (let y = h - 1; y > 0; y -= 3) for (let x = 1; x < w; x += 3) if (is(x, y)) {
        let r = x, t = y; while (is(r + 1, y)) r++; const mid = (x + r) / 2; while (is(mid, t - 1)) t--;
        return [mid, (y + t) / 2];
      }
      return null;
    }, id);
    const press = async id => click(await region(id));

    // Time passes, and the picture is one.
    const year = await page.evaluate(() => window.galaxy.galaxy.year); await until(y => window.galaxy.galaxy.year > y, year);
    let seen = await look(page); await shot('galaxy');
    assert.ok(seen.mean > 0.02 && seen.mean < 0.6 && seen.bright > 0.002, `the galaxy: ${JSON.stringify(seen)}`);

    // A star in the scene: the one nearest the middle that nothing is drawn over. The picture is held still for the click.
    const star = await page.evaluate(() => {
      const s = window.galaxy, e = window.cob3d, [w, h] = e.size; e.L.CAMERA_DRIFT = 0; e.L.WANT_YAW = e.L.CAMERA_YAW;
      let best = null;
      for (let n = 1; n <= 240; n++) { const p = e.pin(s.galaxy.at(n)), d = Math.hypot(p.x - w / 2, p.y - h / 2); if (n !== s.here && p.inside && s.ink.at(p.x, p.y) === null && e.pick(s.scene.cast, p.x, p.y)?.id === `STAR ${n}` && (!best || d < best.d)) best = { n, d, at: [p.x, p.y] }; }
      return best;
    });
    await click(star.at); await until(n => window.galaxy.selected === n, star.n);
    await until(() => window.galaxy.ink.at(...[...Array(innerHeight / 4 | 0)].map((_, i) => [innerWidth / 2, i * 4]).find(p => window.galaxy.ink.at(...p) === 'GO') ?? [-1, -1]) === 'GO' || innerWidth > 700);
    await shot('chosen');

    // Travel there, which ends among its worlds.
    await press('GO'); await until(() => window.galaxy.travel); await page.waitForTimeout(1200); await shot('travel');
    await until(n => window.galaxy.here === n && window.galaxy.view === 'SYSTEM' && !window.galaxy.swap, star.n);
    seen = await look(page); await shot('worlds');
    assert.ok(seen.mean > 0.004 && seen.bright > 0.0005, `the worlds: ${JSON.stringify(seen)}`);
    await page.keyboard.press('1'); await until(() => window.galaxy.world === 1);
    await press('PANEL'); await page.waitForTimeout(400);
    assert.equal(await page.evaluate(() => window.galaxy.world), 1, 'a click on the panel went through it');
    await page.waitForTimeout(1500); await shot('world');
    await press('CLOSE'); await until(() => window.galaxy.world === 0);
    await press('LEAVE'); await until(() => window.galaxy.view === 'GALAXY' && !window.galaxy.swap);

    // The map, a star on it, and one found by name.
    await press('MAP'); await until(() => window.galaxy.map); await page.waitForTimeout(500);
    const home = await page.evaluate(() => window.galaxy.galaxy.homes[2]);
    await press(`AT ${home}`); await until(n => window.galaxy.selected === n, home); await page.waitForTimeout(300); await shot('map');
    await press('MAP CLOSE'); await until(() => !window.galaxy.map);
    const other = await page.evaluate(() => window.galaxy.galaxy.names[window.galaxy.galaxy.homes[3]]);
    await page.fill('#name', other); await page.click('#find button'); await until(n => window.galaxy.galaxy.names[window.galaxy.selected] === n, other);

    // Fly.
    await press('FLY'); await until(() => window.galaxy.flying);
    const from = await page.evaluate(() => { const L = window.cob3d.L; return [L.EYE_X, L.EYE_Y, L.EYE_Z]; });
    await page.keyboard.down('KeyW'); await until(a => { const L = window.cob3d.L; return Math.hypot(L.EYE_X - a[0], L.EYE_Y - a[1], L.EYE_Z - a[2]) > 0.5; }, from); await page.keyboard.up('KeyW');
    await page.keyboard.press('Escape'); await until(() => !window.galaxy.flying);
    notes.push(`${name}: chose a star, travelled there, chose a world, came back, used the map and the search, and flew.`);
  });
}
await visit('another galaxy, by its number, at a star by its name', { width: 1000, height: 700 }, '?seed=1&star=Tavetha', async page => {
  assert.equal(await page.evaluate(() => window.galaxy.galaxy.names[window.galaxy.here]), 'Tavetha');
  assert.equal(await page.textContent('#seed'), 'Galaxy 1');
});

await browser.close(); server.close();
for (const n of notes) console.log(`# ${n}`);
if (process.env.GITHUB_STEP_SUMMARY) await appendFile(process.env.GITHUB_STEP_SUMMARY, `### Living Galaxy in Chrome (${angle})\n\n${notes.map(n => `- ${n}`).join('\n')}\n`);
process.exit(failed ? 1 : 0);
