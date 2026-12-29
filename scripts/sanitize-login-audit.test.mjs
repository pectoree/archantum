import test from 'node:test';
import assert from 'node:assert/strict';
import { sanitizeLoginAuditDump } from './sanitize-login-audit.mjs';

const quote = String.fromCharCode(96);
const tableName = quote + 'loglogin' + quote;
const fixture = [
  '-- Table structure for table ' + tableName,
  'CREATE TABLE ' + tableName + ' (',
  '  ' + quote + 'no' + quote + ' int NOT NULL,',
  '  ' + quote + 'username' + quote + ' varchar(40) NOT NULL,',
  '  ' + quote + 'reg_id' + quote + ' int NOT NULL,',
  '  ' + quote + 'password' + quote + ' varchar(40) NOT NULL,',
  '  ' + quote + 'time' + quote + ' varchar(40) NOT NULL',
  ') ENGINE=MyISAM;',
  '',
  'INSERT INTO ' + tableName + ' (' + [ 'no', 'username', 'reg_id', 'password', 'time' ].map((x) => quote + x + quote).join(', ') + ') VALUES',
  "(1, 'player_one', 10, 'secret,with,comma', '2026-12-30 10:00:00'),",
  "(2, 'player_two', 11, 'another-secret', '2026-12-30 10:01:00');",
  '',
  '-- next table',
].join('\n');

test('removes password column and each row value while preserving audit metadata', () => {
  const result = sanitizeLoginAuditDump(fixture);
  assert.equal(result.changed, true);
  assert.equal(result.rows, 2);
  assert.doesNotMatch(result.content, /password|secret/i);
  assert.match(result.content, /INSERT INTO .* \(\x60no\x60, \x60username\x60, \x60reg_id\x60, \x60time\x60\)/);
  assert.match(result.content, /\(1, 'player_one', 10, '2026-12-30 10:00:00'\)/);
  assert.match(result.content, /\(2, 'player_two', 11, '2026-12-30 10:01:00'\)/);
});

test('is idempotent after the password column and values are removed', () => {
  const first = sanitizeLoginAuditDump(fixture);
  const second = sanitizeLoginAuditDump(first.content);
  assert.equal(second.changed, false);
  assert.equal(second.content, first.content);
});
