// The COBOL, read from disk, for tests that run in Node.
import fs from 'node:fs';
import { CPU_PROGRAMS, GPU_PROGRAMS, BOOKS } from '../app/sim.js';
export const here = f => new URL(f, import.meta.url).pathname;
export const read = f => fs.readFileSync(here(f), 'utf8').replace(/\r\n?/g, '\n');
export const cobol = {
  programs: Object.fromEntries([...CPU_PROGRAMS, ...GPU_PROGRAMS].filter(n => fs.existsSync(here(`../cob/${n}.cob`))).map(n => [n, read(`../cob/${n}.cob`)])),
  books: Object.fromEntries(BOOKS.map(n => [n, read(`../cob/${n}.cpy`)])),
};
