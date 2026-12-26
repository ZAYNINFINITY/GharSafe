import { readFileSync, existsSync } from 'node:fs';
import { resolve, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import Ajv2020 from 'ajv/dist/2020.js';
import addFormats from 'ajv-formats';
import { normalizeMatlabExport } from '../src/contract/normalizeMatlabExport.js';
import { checkInvariants } from '../src/contract/invariants.js';

const __dirname = dirname(fileURLToPath(import.meta.url));
const root = resolve(__dirname, '..');
const schemaPath = resolve(root, 'src', 'contract', 'schema.json');
const dataPath = process.argv[2]
  ? resolve(process.argv[2])
  : resolve(root, 'public', 'data', 'results.json');

if (!existsSync(schemaPath)) {
  console.error('Missing schema. Run: npm run sync-contract');
  process.exit(2);
}
if (!existsSync(dataPath)) {
  console.log('No public/data/results.json found. Honest unavailable state is expected.');
  process.exit(0);
}

const schema = JSON.parse(readFileSync(schemaPath, 'utf8'));
let data;
try {
  data = normalizeMatlabExport(JSON.parse(readFileSync(dataPath, 'utf8')));
} catch (err) {
  console.error(`results.json is not valid JSON: ${err instanceof Error ? err.message : err}`);
  process.exit(1);
}

const ajv = new Ajv2020({ allErrors: true, strict: false });
addFormats(ajv);
const validate = ajv.compile(schema);
if (!validate(data)) {
  console.error('results.json failed schema validation:');
  for (const err of validate.errors || []) console.error(` - ${err.instancePath || '/'} ${err.message}`);
  process.exit(1);
}

const invariantIssues = checkInvariants(data);
if (invariantIssues.length > 0) {
  console.error('results.json failed runtime invariants:');
  for (const issue of invariantIssues) console.error(` - ${issue}`);
  process.exit(1);
}

console.log('results.json is schema-valid and invariant-safe.');
