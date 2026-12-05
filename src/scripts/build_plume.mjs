// Packs Plume (Web Projects/Plume) into plume/Plume.zip, so it can be downloaded and signed with the other downloads!
//   node scripts/build_plume.mjs     (build_source.mjs runs it for you, before it signs the downloads)
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import crypto from 'node:crypto';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const SRC = path.resolve(ROOT, '..', 'Plume');
export function buildPlume() {
  if (!fs.existsSync(path.join(SRC, 'Plume.js'))) { console.log('No Plume folder at ' + SRC + ', so no Plume.zip was made.'); return false; }
  const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'plume-')), dir = path.join(tmp, 'Plume');
  fs.mkdirSync(dir);
  for (const f of ['Plume.js', 'plume.mjs', 'README.md']) fs.copyFileSync(path.join(SRC, f), path.join(dir, f));
  fs.cpSync(path.join(SRC, 'examples'), path.join(dir, 'examples'), { recursive: true, filter: (s) => !/\.DS_Store$/.test(s) });
  fs.writeFileSync(path.join(dir, 'plume'), '#!/bin/sh\n# Runs Plume:  plume build counter.plume --out dist\nSELF="$0"\nwhile [ -h "$SELF" ]; do L=$(readlink "$SELF"); case "$L" in /*) SELF="$L" ;; *) SELF="$(dirname "$SELF")/$L" ;; esac; done\nDIR=$(cd "$(dirname "$SELF")" && pwd)\nexec node "$DIR/plume.mjs" "$@"\n', { mode: 0o755 });
  fs.writeFileSync(path.join(dir, 'plume.cmd'), '@echo off\r\nnode "%~dp0plume.mjs" %*\r\n');
  fs.writeFileSync(path.join(dir, 'LICENSE.txt'), 'This is free and unencumbered software released into the public domain (the Unlicense).\nAnyone is free to copy, modify, publish, use, compile, sell, or distribute this software, for any purpose, commercial or not, and by any means.\nFor more information, see https://unlicense.org\n');
  fs.writeFileSync(path.join(dir, 'START HERE.txt'), 'Plume: small Svelte-like components in one file!\n\n1. Install Node.js (https://nodejs.org), version 18 or newer.\n2. In this folder run:   node plume.mjs build examples/counter.plume --out dist\n   (on a Mac or Linux you can also use ./plume, on Windows plume.cmd)\n3. Open examples/demo.html in a browser to see components running.\n\nThe full guide is on https://radii-office.com/docs.html#/plume\n');
  fs.mkdirSync(path.join(ROOT, 'plume'), { recursive: true });
  const out = path.join(ROOT, 'plume', 'Plume.zip'); fs.rmSync(out, { force: true });
  execFileSync('zip', ['-r', '-q', '-X', out, 'Plume'], { cwd: tmp });
  fs.rmSync(tmp, { recursive: true, force: true });
  fs.writeFileSync(out + '.sha256', crypto.createHash('sha256').update(fs.readFileSync(out)).digest('hex') + '  Plume.zip\n');
  console.log('Plume.zip made (' + fs.statSync(out).size + ' bytes)!');
  return true;
}
if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) buildPlume();
