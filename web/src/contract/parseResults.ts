import Ajv2020 from 'ajv/dist/2020.js';
import addFormats from 'ajv-formats';
import schema from './schema.json';
import type { Results } from './branded.generated';
import { normalizeMatlabExport } from './normalizeMatlabExport.js';
import { checkInvariants } from './invariants.js';

export type ContractValidationKind = 'schema' | 'invariant';

export class ContractValidationError extends Error {
  readonly issues: string[];
  readonly kind: ContractValidationKind;

  constructor(issues: string[], kind: ContractValidationKind) {
    super(`results.json failed contract validation (${issues.length} issue${issues.length === 1 ? '' : 's'})`);
    this.name = 'ContractValidationError';
    this.issues = issues;
    this.kind = kind;
  }
}

const ajv = new Ajv2020({ allErrors: true, strict: false });
addFormats(ajv);
const validate = ajv.compile(schema);

/**
 * The single validation boundary for MATLAB output.
 *
 * Schema validation (Ajv 2020-12 + formats) runs first, then the structural
 * invariants JSON Schema cannot express. Only after both pass is the value
 * asserted as the branded `Results` type. No other file may assert a branded
 * contract type.
 */
export function parseResults(raw: unknown): Results {
  // Keep `raw` as `unknown`: Ajv's generated type guard is an internal detail
  // of the validator, not a substitute for the branded contract type.
  const input: unknown = normalizeMatlabExport(raw);
  if (!validate(input)) {
    const issues = (validate.errors ?? []).map((error) => {
      const path = error.instancePath || '/';
      return `${path} ${error.keyword}: ${error.message ?? 'invalid'}`;
    });
    throw new ContractValidationError(issues, 'schema');
  }

  const issues = checkInvariants(input);
  if (issues.length > 0) {
    throw new ContractValidationError(issues, 'invariant');
  }

  // Controlled brand assertion: the checks above are the only way to reach it.
  // Return the normalized value that was validated, never the un-normalized input.
  return input as unknown as Results;
}
