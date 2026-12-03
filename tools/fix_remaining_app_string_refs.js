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

const wordMap = new Map(Object.entries({
  'نشكرك': 'thankYou', 'على': 'on', 'التسجيل': 'registration', 'في': 'in',
  'منصتنا': 'ourPlatform', 'يتم': 'is', 'حالياً': 'currently',
  'مراجعة': 'review', 'حسابك': 'yourAccount', 'من': 'from', 'قبل': 'by',
  'فريقنا': 'ourTeam', 'وسيت': 'andWill', 'تم': 'done', 'التحقق': 'verified',
  'رقم': 'number', 'الهاتف': 'phone', 'يمكنك': 'youCan', 'تصفح': 'browse',
  'المنصة': 'platform', 'للاستفادة': 'benefit', 'الخدمات': 'services',
  'يجب': 'must', 'تو': 'verify', 'المزادات': 'auctions', 'كزائر': 'asGuest',
  'لكن': 'but', 'المزايدة': 'bidding', 'والبث': 'andLive',
  'المباشر': 'live', 'تتطلب': 'requires', 'حسابًا': 'account',
  'بمتابعتك': 'byContinuing', 'فإنك': 'you', 'توافق': 'agree',
  'لا': 'no', 'توجد': 'no', 'محادثات': 'conversations', 'حاليًا': 'currently',
  'مرحبًا': 'welcome', 'بك': 'you', 'نتائج': 'results', 'الرياض': 'riyadh',
  'السعودية': 'saudiArabia', 'جدة': 'jeddah', 'اختر': 'choose',
  'مكانًا': 'place', 'بإضاءة': 'lighting', 'جيدة': 'good',
  'قيمة': 'value', 'أن': 'to', 'يكون': 'be', 'رقمًا': 'number',
  'أكبر': 'greater', 'أو': 'or', 'يساوي': 'equal', 'هل': 'is',
  'أنت': 'you', 'متأكد': 'sure', 'حذف': 'delete', 'هذا': 'this',
  'المنتج': 'product', 'لن': 'willNot', 'يظهر': 'show', 'سوقك': 'yourMarket',
  'بعد': 'after', 'الحذف': 'delete', 'مباع': 'sold', 'لم': 'not',
  'يصلك': 'received', 'الكود': 'code', 'تاريخ': 'date', 'النهاية': 'end',
}));

const translit = {
  ا: 'a', أ: 'a', إ: 'i', آ: 'a', ب: 'b', ت: 't', ث: 'th', ج: 'j', ح: 'h',
  خ: 'kh', د: 'd', ذ: 'th', ر: 'r', ز: 'z', س: 's', ش: 'sh', ص: 's',
  ض: 'd', ط: 't', ظ: 'z', ع: 'a', غ: 'gh', ف: 'f', ق: 'q', ك: 'k',
  ل: 'l', م: 'm', ن: 'n', ه: 'h', ة: 'h', و: 'w', ي: 'y', ى: 'a',
  ئ: 'y', ؤ: 'w', ء: '', 'ُ': '', 'ً': '', 'ٌ': '', 'ِ': '', 'َ': '', 'ّ': '',
};

function fallbackWord(word) {
  return [...word].map((ch) => translit[ch] ?? ch).join('');
}

function toCamel(parts) {
  return parts.filter(Boolean).map((part, index) => {
    const ascii = part.replace(/[^A-Za-z0-9]/g, '');
    if (!ascii) return '';
    return index === 0
      ? ascii.charAt(0).toLowerCase() + ascii.slice(1)
      : ascii.charAt(0).toUpperCase() + ascii.slice(1);
  }).join('') || 'arabicText';
}

function nameFromRaw(raw) {
  if (raw === 'continue') return 'continueText';
  if (raw.includes('طھط')) return 'dateEnd';
  const words = raw
    .replace(/[؟،]/g, '_')
    .replace(/_/g, ' ')
    .replace(/[^\u0621-\u064AA-Za-z0-9 ]+/g, ' ')
    .trim()
    .split(/\s+/)
    .filter(Boolean);
  return toCamel(words.map((word) => wordMap.get(word) ?? fallbackWord(word)));
}

let appStrings = read(appStringsPath);
const files = walk(libDir);

appStrings = appStrings.replace(/\bstatic const String continue\b/g, 'static const String continueText');
appStrings = appStrings.replace(/\bstatic String continue\(/g, 'static String continueText(');
appStrings = appStrings.replace(
  /static\s+const\s+String\s+dateEnd\s*=\s*'طھط§ط±ظٹط® ط§ظ„ظ†ظ‡ط§ظٹط©';/,
  "static const String dateEnd = 'تاريخ النهاية';",
);
if (!appStrings.includes('static const String dateEnd =')) {
  appStrings = appStrings.replace(
    /\n\s*\/\/ Centralized Arabic texts from screens and managers\./,
    "\n  static const String dateEnd = 'تاريخ النهاية';\n\n  // Centralized Arabic texts from screens and managers.",
  );
}

const memberDefRegex = /(static\s+(?:const\s+)?String\s+)([^\s=(]+)(?=[\s=(])/g;
const replacements = new Map();
appStrings = appStrings.replace(memberDefRegex, (full, prefix, name) => {
  if (/^[A-Za-z_][A-Za-z0-9_]*$/.test(name) && name !== 'continue') return full;
  const next = nameFromRaw(name);
  replacements.set(name, next);
  return `${prefix}${next}`;
});
replacements.set('continue', 'continueText');
replacements.set('طھط_ط_ظٹط_ط_ظ_ظ_ظ_ط_ظٹط', 'dateEnd');

function replaceRefs(source) {
  let next = source;
  const refRegex = /AppStrings\.([^\s,);\]}]+)(?=[\s,);\]}])/g;
  next = next.replace(refRegex, (full, name) => {
    if (/^[A-Za-z_][A-Za-z0-9_]*$/.test(name) && name !== 'continue') return full;
    return `AppStrings.${replacements.get(name) ?? nameFromRaw(name)}`;
  });
  return next.replace(/AppStrings\.continue\b/g, 'AppStrings.continueText');
}

appStrings = replaceRefs(appStrings);
for (const file of files) {
  const source = read(file);
  const next = replaceRefs(source);
  if (next !== source) write(file, next);
}

write(appStringsPath, appStrings);
console.log(`Fixed ${replacements.size} remaining refs.`);
