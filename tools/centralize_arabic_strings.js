const fs = require('fs');
const path = require('path');

const root = process.cwd();
const appStringsPath = path.join(root, 'lib', 'util', 'constants', 'app_strings.dart');
const libDir = path.join(root, 'lib');

const arabicRange = /[\u0600-\u06FF]/;
const nonNameChars = /[^\u0600-\u06FFA-Za-z0-9]+/g;

function read(file) {
  return fs.readFileSync(file, 'utf8');
}

function write(file, content) {
  fs.writeFileSync(file, content, 'utf8');
}

function walk(dir, out = []) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      walk(full, out);
    } else if (entry.isFile() && full.endsWith('.dart')) {
      out.push(full);
    }
  }
  return out;
}

function stripDartStringQuotes(source) {
  return source.slice(1, -1);
}

function normalizeNameFromText(text, fallback) {
  let value = text
    .replace(/\$\{[^}]+\}/g, ' قيمة ')
    .replace(/\$[A-Za-z_][A-Za-z0-9_]*/g, ' قيمة ')
    .replace(/[٠-٩0-9]+/g, ' رقم ')
    .replace(/Agora/g, 'agora')
    .replace(/KNET/g, 'knet')
    .replace(/VISA/g, 'visa')
    .replace(/MasterCard/g, 'masterCard')
    .replace(nonNameChars, '_')
    .replace(/^_+|_+$/g, '')
    .replace(/_+/g, '_');

  if (!value) value = fallback;
  if (/^[0-9]/.test(value)) value = `رقم_${value}`;
  if (value.length > 70) value = value.slice(0, 70).replace(/_+$/g, '');
  return value || fallback;
}

function uniqueName(base, used) {
  let name = base;
  let i = 2;
  while (used.has(name)) {
    name = `${base}_${i++}`;
  }
  used.add(name);
  return name;
}

function escapeForSingleQuote(text) {
  return text.replace(/\\/g, '\\\\').replace(/'/g, "\\'");
}

function parseExistingNames(appStrings) {
  const used = new Set();
  const memberRegex = /static\s+(?:const\s+)?String\s+([A-Za-z_\u0600-\u06FF][A-Za-z0-9_\u0600-\u06FF]*)\s*(?:=|\()/g;
  let match;
  while ((match = memberRegex.exec(appStrings)) !== null) {
    used.add(match[1]);
  }
  return used;
}

function renameGeneratedTextKeys(appStrings, files) {
  const used = parseExistingNames(appStrings);
  const replacements = new Map();

  appStrings = appStrings.replace(
    /static\s+const\s+String\s+(text\d{3})\s*=\s*'([\s\S]*?)';/g,
    (full, oldName, value) => {
      const newName = uniqueName(normalizeNameFromText(value, oldName), used);
      replacements.set(oldName, newName);
      return full.replace(oldName, newName);
    },
  );

  appStrings = appStrings.replace(
    /static\s+String\s+(text\d{3})\(([^)]*)\)\s*=>\s*'([\s\S]*?)';/g,
    (full, oldName, args, value) => {
      const newName = uniqueName(normalizeNameFromText(value, oldName), used);
      replacements.set(oldName, newName);
      return full.replace(oldName, newName);
    },
  );

  appStrings = appStrings.replace(
    /ignore_for_file: ([^\n\r]*)/,
    (full, rules) => {
      const set = new Set(rules.split(',').map((r) => r.trim()).filter(Boolean));
      set.add('non_constant_identifier_names');
      return `ignore_for_file: ${Array.from(set).join(', ')}`;
    },
  );

  for (const file of files) {
    let source = read(file);
    let next = source;
    for (const [oldName, newName] of replacements) {
      next = next.replace(new RegExp(`AppStrings\\.${oldName}\\b`, 'g'), `AppStrings.${newName}`);
    }
    if (next !== source) write(file, next);
  }

  return { appStrings, replacements };
}

function centralizeHardcodedArabic(appStrings, files) {
  const used = parseExistingNames(appStrings);
  const valueToName = new Map();
  const additions = [];

  const existingConstRegex = /static\s+const\s+String\s+([A-Za-z_\u0600-\u06FF][A-Za-z0-9_\u0600-\u06FF]*)\s*=\s*'([\s\S]*?)';/g;
  let existing;
  while ((existing = existingConstRegex.exec(appStrings)) !== null) {
    valueToName.set(existing[2], existing[1]);
  }

  function getNameForValue(value) {
    if (valueToName.has(value)) return valueToName.get(value);
    const name = uniqueName(normalizeNameFromText(value, 'arabicText'), used);
    valueToName.set(value, name);
    additions.push(`  static const String ${name} = '${escapeForSingleQuote(value)}';`);
    return name;
  }

  const literalRegex = /(?<![A-Za-z0-9_])('([^'\\]*(?:\\.[^'\\]*)*)'|"([^"\\]*(?:\\.[^"\\]*)*)")/g;
  for (const file of files) {
    if (file === appStringsPath) continue;
    let source = read(file);
    let changed = false;
    const next = source.replace(literalRegex, (full, _quoted, single, double, offset) => {
      const value = single ?? double;
      if (!arabicRange.test(value)) return full;
      if (value.includes('$')) return full;
      if (source.slice(Math.max(0, offset - 20), offset).includes('AppStrings.')) return full;
      const name = getNameForValue(value);
      changed = true;
      return `AppStrings.${name}`;
    });

    if (!changed) continue;
    let finalSource = next;
    if (!finalSource.includes("package:camel_market/util/constants/app_strings.dart")) {
      const importLine = "import 'package:camel_market/util/constants/app_strings.dart';\n";
      const lastImport = [...finalSource.matchAll(/^import\s+['"][^'"]+['"];\r?$/gm)].pop();
      if (lastImport) {
        const insertAt = lastImport.index + lastImport[0].length;
        finalSource = `${finalSource.slice(0, insertAt)}\n${importLine}${finalSource.slice(insertAt)}`;
      } else {
        finalSource = `${importLine}${finalSource}`;
      }
    }
    write(file, finalSource);
  }

  if (additions.length) {
    appStrings = appStrings.replace(
      /\n\s*\/\/ Disable instantiation\s*\n\s*AppStrings\._\(\);\s*\n}/,
      `\n\n  // Centralized Arabic texts from screens and managers.\n${additions.join('\n')}\n\n  // Disable instantiation\n  AppStrings._();\n}`,
    );
  }

  return appStrings;
}

let appStrings = read(appStringsPath);
const files = walk(libDir);

const renamed = renameGeneratedTextKeys(appStrings, files);
appStrings = renamed.appStrings;
appStrings = centralizeHardcodedArabic(appStrings, files);

write(appStringsPath, appStrings);

console.log(`Renamed ${renamed.replacements.size} generated text keys.`);
