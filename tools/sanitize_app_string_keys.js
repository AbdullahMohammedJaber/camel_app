const fs = require('fs');
const path = require('path');

const root = process.cwd();
const appStringsPath = path.join(root, 'lib', 'util', 'constants', 'app_strings.dart');
const libDir = path.join(root, 'lib');

function read(file) {
  return fs.readFileSync(file, 'utf8');
}

function write(file, content) {
  fs.writeFileSync(file, content, 'utf8');
}

function walk(dir, out = []) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) walk(full, out);
    else if (entry.isFile() && full.endsWith('.dart')) out.push(full);
  }
  return out;
}

function escapeRegExp(value) {
  return value.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

function cleanName(name) {
  return name
    .replace(/[^\u0621-\u064AA-Za-z0-9_]+/g, '_')
    .replace(/^_+|_+$/g, '')
    .replace(/_+/g, '_') || 'arabicText';
}

function unique(name, used) {
  let candidate = name;
  let i = 2;
  while (used.has(candidate)) candidate = `${name}_${i++}`;
  used.add(candidate);
  return candidate;
}

let appStrings = read(appStringsPath);
const files = walk(libDir);
const definitions = [];

appStrings.replace(/static\s+const\s+String\s+([^\s=]+)\s*=\s*'([\s\S]*?)';/g, (full, name, value) => {
  definitions.push({ name, value, kind: 'const' });
  return full;
});

appStrings.replace(/static\s+String\s+([^\s(]+)\(([^)]*)\)\s*=>\s*'([\s\S]*?)';/g, (full, name, args, value) => {
  definitions.push({ name, value, kind: 'function' });
  return full;
});

const used = new Set();
const replacements = new Map();
for (const def of definitions) {
  let preferred = cleanName(def.name);
  if (def.value === 'طھط§ط±ظٹط® ط§ظ„ظ†ظ‡ط§ظٹط©') preferred = 'تاريخ_النهاية';
  const next = unique(preferred, used);
  if (next !== def.name) replacements.set(def.name, next);
}

function replaceNames(source) {
  let next = source;
  for (const [oldName, newName] of replacements) {
    next = next.replace(new RegExp(`AppStrings\\.${escapeRegExp(oldName)}\\b`, 'g'), `AppStrings.${newName}`);
    next = next.replace(new RegExp(`(static\\s+(?:const\\s+)?String\\s+)${escapeRegExp(oldName)}(?=[\\s=(])`, 'g'), `$1${newName}`);
  }
  return next;
}

appStrings = replaceNames(appStrings);
appStrings = appStrings.replace(
  /static\s+const\s+String\s+تاريخ_النهاية(_\d+)?\s*=\s*'طھط§ط±ظٹط® ط§ظ„ظ†ظ‡ط§ظٹط©';\n/g,
  '',
);

for (const file of files) {
  const source = read(file);
  const next = replaceNames(source);
  if (next !== source) write(file, next);
}

write(appStringsPath, appStrings);
console.log(`Sanitized ${replacements.size} string keys.`);
