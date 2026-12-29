import { readFile, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { pathToFileURL } from 'node:url';

const quote = String.fromCharCode(96);
const tableName = quote + 'loglogin' + quote;

function findStatementEnd(sql, start) {
  let inQuote = false;
  for (let i = start; i < sql.length; i++) {
    const char = sql[i];
    if (inQuote) {
      if (char === '\\') i++;
      else if (char === "'" && sql[i + 1] === "'") i++;
      else if (char === "'") inQuote = false;
      continue;
    }
    if (char === "'") inQuote = true;
    else if (char === ';') return i;
  }
  throw new Error('Could not find the end of the loglogin INSERT statement.');
}

function splitSqlFields(tuple) {
  const fields = [];
  let start = 0;
  let depth = 0;
  let inQuote = false;
  for (let i = 0; i < tuple.length; i++) {
    const char = tuple[i];
    if (inQuote) {
      if (char === '\\') i++;
      else if (char === "'" && tuple[i + 1] === "'") i++;
      else if (char === "'") inQuote = false;
      continue;
    }
    if (char === "'") inQuote = true;
    else if (char === '(') depth++;
    else if (char === ')') depth--;
    else if (char === ',' && depth === 0) {
      fields.push(tuple.slice(start, i).trim());
      start = i + 1;
    }
  }
  fields.push(tuple.slice(start).trim());
  return fields;
}

function parseSqlTuples(values) {
  const tuples = [];
  let cursor = 0;
  while (cursor < values.length) {
    while (cursor < values.length && /[\\s,]/.test(values[cursor])) cursor++;
    if (cursor >= values.length) break;
    if (values[cursor] !== '(') throw new Error('Unexpected token while reading loglogin rows.');

    const start = ++cursor;
    let depth = 1;
    let inQuote = false;
    while (cursor < values.length && depth > 0) {
      const char = values[cursor];
      if (inQuote) {
        if (char === '\\') cursor++;
        else if (char === "'" && values[cursor + 1] === "'") cursor++;
        else if (char === "'") inQuote = false;
      } else if (char === "'") {
        inQuote = true;
      } else if (char === '(') {
        depth++;
      } else if (char === ')') {
        depth--;
      }
      cursor++;
    }
    if (depth !== 0 || inQuote) throw new Error('Malformed loglogin row in SQL dump.');
    tuples.push(splitSqlFields(values.slice(start, cursor - 1)));
  }
  return tuples;
}

export function sanitizeLoginAuditDump(sql) {
  const tableMarker = '-- Table structure for table ' + tableName;
  const tableStart = sql.indexOf(tableMarker);
  if (tableStart < 0) throw new Error('loglogin table section not found in SQL dump.');

  const createMarker = 'CREATE TABLE ' + tableName + ' (';
  const createStart = sql.indexOf(createMarker, tableStart);
  const createEnd = sql.indexOf(') ENGINE=', createStart);
  if (createStart < 0 || createEnd < 0) throw new Error('loglogin CREATE TABLE statement is malformed.');

  const createBodyStart = sql.indexOf('\n', createStart) + 1;
  const createLines = sql.slice(createBodyStart, createEnd).split(/\r?\n/);
  const passwordLine = createLines.findIndex((line) => /^\s*\x60password\x60\s+/i.test(line));

  const insertStart = sql.indexOf('INSERT INTO ' + tableName, createEnd);
  if (insertStart < 0) {
    if (passwordLine < 0) return { content: sql, changed: false, rows: 0 };
    throw new Error('loglogin password column exists but its data INSERT is missing.');
  }

  const columnsOpen = sql.indexOf('(', insertStart);
  const columnsClose = sql.indexOf(')', columnsOpen);
  const valuesKeyword = sql.indexOf('VALUES', columnsClose);
  if (columnsOpen < 0 || columnsClose < 0 || valuesKeyword < 0) {
    throw new Error('loglogin INSERT column list is malformed.');
  }
  const columns = splitSqlFields(sql.slice(columnsOpen + 1, columnsClose))
    .map((column) => column.replace(/^\x60|\x60$/g, '').trim());
  const passwordIndex = columns.findIndex((column) => column.toLowerCase() === 'password');
  if (passwordIndex < 0) {
    if (passwordLine < 0) return { content: sql, changed: false, rows: 0 };
    throw new Error('loglogin password column is missing from its INSERT statement.');
  }

  const valuesStart = valuesKeyword + 'VALUES'.length;
  const statementEnd = findStatementEnd(sql, valuesStart);
  const rows = parseSqlTuples(sql.slice(valuesStart, statementEnd));
  if (!rows.length) throw new Error('No loglogin rows were found to sanitize.');
  for (let index = 0; index < rows.length; index++) {
    if (rows[index].length !== columns.length) {
      throw new Error('loglogin row ' + (index + 1) + ' has an unexpected number of values.');
    }
  }

  const safeColumns = columns.filter((_, index) => index !== passwordIndex);
  const safeRows = rows.map((row) => row.filter((_, index) => index !== passwordIndex));
  const safeCreateLines = createLines.filter((_, index) => index !== passwordLine);
  const safeCreateBody = safeCreateLines.join('\n');
  const safeInsert = 'INSERT INTO ' + tableName + ' ('
    + safeColumns.map((column) => quote + column + quote).join(', ')
    + ') VALUES\n'
    + safeRows.map((row, index) => '(' + row.join(', ') + ')'
      + (index === safeRows.length - 1 ? ';' : ',')).join('\n')
    + '\n';

  const withSafeCreate = sql.slice(0, createBodyStart) + safeCreateBody + sql.slice(createEnd);
  const adjustedInsertStart = withSafeCreate.indexOf('INSERT INTO ' + tableName, createStart);
  const adjustedValuesStart = withSafeCreate.indexOf('VALUES', adjustedInsertStart) + 'VALUES'.length;
  const adjustedEnd = findStatementEnd(withSafeCreate, adjustedValuesStart);
  const content = withSafeCreate.slice(0, adjustedInsertStart)
    + safeInsert
    + withSafeCreate.slice(adjustedEnd + 1);
  return { content, changed: true, rows: rows.length };
}

async function main() {
  const file = process.argv[2];
  if (!file) throw new Error('Usage: node scripts/sanitize-login-audit.mjs <sql-dump>');
  const fullPath = path.resolve(file);
  const source = await readFile(fullPath, 'utf8');
  const result = sanitizeLoginAuditDump(source);
  if (!result.changed) {
    process.stdout.write('Login audit dump already sanitized.\\n');
    return;
  }
  await writeFile(fullPath, result.content, 'utf8');
  process.stdout.write('Sanitized ' + result.rows
    + ' login audit rows; removed the plaintext password column and values.\\n');
}

if (process.argv[1] && import.meta.url === pathToFileURL(path.resolve(process.argv[1])).href) {
  main().catch((error) => {
    process.stderr.write('Login audit dump sanitization failed: ' + error.message + '\\n');
    process.exitCode = 1;
  });
}
