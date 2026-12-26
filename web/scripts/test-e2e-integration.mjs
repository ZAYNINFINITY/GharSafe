// Verify the launcher, auto-path selection, watcher and actual HTTP responses.
// Only a disposable mirror is modified; genuine MATLAB fixtures stay unchanged.
import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import { createServer } from 'node:net';
import { cp, mkdir, mkdtemp, readFile, rename, rm, symlink, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = fileURLToPath(new URL('../', import.meta.url));
const fixtures = join(root, '../matlab/verification-output');
const initial = await readFile(join(fixtures, 'default-results.json'));
const custom = await readFile(join(fixtures, 'custom-results.json'));
assert.notDeepEqual(JSON.parse(initial).scenarios, JSON.parse(custom).scenarios);
const sandbox = await mkdtemp(join(tmpdir(), 'gharsafe-auto-test-'));
const web = join(sandbox, 'web');
const drive = join(sandbox, 'MATLAB Drive');
const matlab = join(drive, 'GharSafeV2', 'matlab');
const source = join(matlab, 'results.json');
let launcher;
let passed = 0;
async function waitFor(label, predicate) {
  for (let i = 0; i < 120; i++) {
    try { if (await predicate()) { console.log('PASS:', label); passed++; return; } } catch {}
    await new Promise(done => setTimeout(done, 250));
  }
  throw new Error('Timed out: ' + label);
}
async function exportFixture(path, content) {
  await writeFile(path + '.tmp', content);
  await rename(path + '.tmp', path);
}
try {
  await mkdir(web);
  for (const name of ['scripts','src','public','package.json','vite.config.ts','index.html','tsconfig.json','tsconfig.node.json']) {
    await cp(join(root,name), join(web,name), {recursive:true});
  }
  await symlink(join(root,'node_modules'), join(web,'node_modules'), 'junction');
  await mkdir(matlab,{recursive:true});
  await writeFile(join(matlab,'GharSafe.m'), '% Test marker for a mirrored MATLAB project.');
  const socket = createServer();
  await new Promise(done => socket.listen(0,'127.0.0.1',done));
  const port = socket.address().port;
  await new Promise(done => socket.close(done));
  const url = 'http://127.0.0.1:' + port;
  const env = {...process.env, GHARSAFE_MATLAB_DRIVE:drive, GHARSAFE_PORT:String(port), GHARSAFE_NO_OPEN:'1'};
  delete env.GHARSAFE_RESULTS_PATH;
  launcher = spawn(process.execPath,['scripts/start-gharsafe.mjs'], {cwd:web,env,stdio:'inherit'});
  const fetchData = async path => {
    const response = await fetch(url + path, {cache:'no-store'});
    assert.equal(response.status,200);
    return response;
  };
  const status = async () => (await fetchData('/data/sync-status.json')).json();
  const bytes = async () => Buffer.from(await (await fetchData('/data/results.json')).arrayBuffer());
  await waitFor('Vite server and missing-source state', async () => (await status()).state === 'waiting');
  await exportFixture(source,initial);
  await waitFor('Default genuine fixture synced byte-for-byte', async () => (await status()).state === 'synced' && (await bytes()).equals(initial));
  await exportFixture(source,custom);
  await waitFor('Custom genuine fixture synced without user input', async () => (await status()).state === 'synced' && (await bytes()).equals(custom));
  const served = await fetchData('/data/results.json');
  assert.equal(served.headers.get('cache-control'),'no-store');
  console.log('PASS: HTTP no-store prevents stale cached exports'); passed++;
  await exportFixture(source,Buffer.from('{"invalid":true}'));
  await waitFor('Invalid export retains last valid custom snapshot', async () => (await status()).state === 'error' && (await bytes()).equals(custom));
  await rm(source);
  await waitFor('Missing export retains last valid snapshot', async () => (await status()).state === 'waiting' && (await bytes()).equals(custom));
  // If the synced project includes web/public/data, the MATLAB menu switches there.
  const alternate = join(matlab,'../web/public/data/results.json');
  await mkdir(join(alternate,'..'),{recursive:true});
  await exportFixture(alternate,initial);
  await waitFor('Auto-detected MATLAB menu web-data location', async () => (await status()).state === 'synced' && (await bytes()).equals(initial));
  console.log(`PASS: ${passed}/${passed} launcher/worker/HTTP checks (local fixture mirror, not cloud Connector).`);
} finally {
  if (launcher && launcher.exitCode === null) {
    launcher.kill();
    await new Promise(done => launcher.once('exit',done));
  }
  await rm(sandbox,{recursive:true,force:true});
}
