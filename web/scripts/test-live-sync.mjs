// Integration test uses a copy of a genuine export as a fixture, never MATLAB simulation.
import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import { mkdtemp, readFile, writeFile, rm, cp, mkdir, symlink } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { normalizeMatlabExport } from '../src/contract/normalizeMatlabExport.js';

const root = fileURLToPath(new URL('../', import.meta.url));
const fixture = await readFile(join(root, 'public/data/results.json'));
const sandbox = await mkdtemp(join(tmpdir(), 'gharsafe-live-test-'));
const source = join(sandbox, 'source.json');
const dest = join(sandbox, 'public/data/results.json');
const status = join(sandbox, 'public/data/sync-status.json');
let worker;
async function waitFor(predicate) {
  for (let i = 0; i < 100; i++) {
    try { if (await predicate()) return; } catch {}
    await new Promise((resolve) => setTimeout(resolve, 200));
  }
  throw new Error('Timed out waiting for worker');
}
const readStatus = async () => JSON.parse(await readFile(status, 'utf8'));
try {
  await cp(join(root, 'scripts'), join(sandbox, 'scripts'), { recursive: true });
  await cp(join(root, 'src/contract'), join(sandbox, 'src/contract'), { recursive: true });
  await cp(join(root, 'package.json'), join(sandbox, 'package.json'));
  await symlink(resolve(root, 'node_modules'), join(sandbox, 'node_modules'), 'junction');
  await mkdir(join(sandbox, 'public/data'), { recursive: true });
  await writeFile(dest, fixture);
  worker = spawn(process.execPath, [join(sandbox, 'scripts/sync-matlab-results.mjs'), source, '--watch'], { stdio: 'inherit' });
  await waitFor(async () => (await readStatus()).state === 'waiting');
  await writeFile(source, fixture);
  await waitFor(async () => (await readStatus()).state === 'synced');
  assert.deepEqual(await readFile(dest), fixture);
  const updated = JSON.parse(fixture);
  updated.meta.generatedAt = '2026-12-25T00:00:00Z';
  const next = Buffer.from(JSON.stringify(updated));
  await writeFile(source, next);
  await waitFor(async () => (await readStatus()).generatedAt === updated.meta.generatedAt);
  assert.deepEqual(await readFile(dest), next);
  await writeFile(source, '{"bad":true}');
  await waitFor(async () => (await readStatus()).state === 'error');
  assert.deepEqual(await readFile(dest), next);
  await rm(source);
  await waitFor(async () => (await readStatus()).state === 'waiting');
  await writeFile(source, fixture);
  await waitFor(async () => (await readStatus()).state === 'synced');
  assert.deepEqual(await readFile(dest), fixture);
  const blank = { scenes: [], scenarios: { co: { threshold: { future: { source: 'none', status: 'no_crossing', crossingDir: [] } } } } };
  assert.equal(normalizeMatlabExport(blank).scenarios.co.threshold.future.crossingDir, null);
  blank.scenarios.co.threshold.future = { source: 'continuous', status: 'found', crossingDir: [] };
  assert.deepEqual(normalizeMatlabExport(blank).scenarios.co.threshold.future.crossingDir, []);
  console.log('PASS: waiting, initial import, updated export, invalid export protection, recovery, empty direction adapter.');
} finally {
  if (worker && worker.exitCode === null) {
    worker.kill();
    await new Promise((done) => worker.once('exit', done));
  }
  await rm(sandbox, { recursive: true, force: true });
}
