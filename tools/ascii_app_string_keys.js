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
  'حسابك': 'yourAccount',
  'حساب': 'account',
  'قيد': 'under',
  'المراجعة': 'review',
  'مراجعة': 'review',
  'نشكرك': 'thankYou',
  'على': 'on',
  'التسجيل': 'registration',
  'في': 'in',
  'منصتنا': 'ourPlatform',
  'يتم': 'is',
  'حالياً': 'currently',
  'حاليا': 'currently',
  'من': 'from',
  'قبل': 'by',
  'فريقنا': 'ourTeam',
  'وسيتم': 'andWillBe',
  'تفعيله': 'activated',
  'خلال': 'within',
  'ساعة': 'hour',
  'تخطي': 'skip',
  'إرسال': 'send',
  'تسجيل': 'login',
  'الدخول': 'login',
  'الخروج': 'logout',
  'هل': 'is',
  'أنت': 'you',
  'متأكد': 'sure',
  'أنك': 'you',
  'تريد': 'want',
  'يمكنك': 'youCan',
  'مرة': 'again',
  'أخرى': 'again',
  'أي': 'any',
  'وقت': 'time',
  'إلغاء': 'cancel',
  'مطلوب': 'required',
  'الميزة': 'feature',
  'تحتاج': 'needs',
  'إلى': 'to',
  'والمصادقة': 'andVerification',
  'قبل': 'before',
  'المتابعة': 'continue',
  'تصفح': 'browse',
  'المزادات': 'auctions',
  'كزائر': 'asGuest',
  'لكن': 'but',
  'المزايدة': 'bidding',
  'والبث': 'andLive',
  'المباشر': 'live',
  'تتطلب': 'requires',
  'حسابًا': 'account',
  'لاحقًا': 'later',
  'بمتابعتك': 'byContinuing',
  'فإنك': 'you',
  'توافق': 'agree',
  'شروط': 'terms',
  'الخدمة': 'service',
  'سياسة': 'policy',
  'الخصوصية': 'privacy',
  'ك': 'as',
  'بائع': 'seller',
  'مزارع': 'farms',
  'شيك': 'camel_market',
  'مزرعة': 'farm',
  'إكسسوارات': 'accessories',
  'جاري': 'loading',
  'الاتصال': 'connection',
  'بالدردشة': 'chat',
  'المباشرة': 'live',
  'تم': 'done',
  'تحميل': 'loading',
  'الرسائل': 'messages',
  'ولكن': 'but',
  'تعذر': 'failed',
  'إعادة': 'retry',
  'المحاولة': 'tryAgain',
  'لا': 'no',
  'توجد': 'no',
  'رسائل': 'messages',
  'بعد': 'yet',
  'أرسل': 'send',
  'رسالة': 'message',
  'جديدة': 'new',
  'محادثات': 'conversations',
  'الأسواق': 'markets',
  'وتواصل': 'contact',
  'البائعين': 'sellers',
  'اسم': 'name',
  'المستخدم': 'user',
  'الآن': 'now',
  'منذ': 'since',
  'قيمة': 'value',
  'دقيقة': 'minute',
  'أمس': 'yesterday',
  'السبت': 'saturday',
  'الأحد': 'sunday',
  'الاثنين': 'monday',
  'الثلاثاء': 'tuesday',
  'الأربعاء': 'wednesday',
  'الخميس': 'thursday',
  'الجمعة': 'friday',
  'المحادثات': 'conversations',
  'ابحث': 'search',
  'تفاصيل': 'details',
  'المزاد': 'auction',
  'الكويت': 'kuwait',
  'غير': 'not',
  'معروف': 'known',
  'أعلى': 'highest',
  'سعر': 'price',
  'مزايدة': 'bid',
  'ريال': 'riyal',
  'قبول': 'accept',
  'عدد': 'count',
  'البداية': 'start',
  'الحالي': 'current',
  'منتهي': 'ended',
  'للمزاد': 'auction',
  'تهيئة': 'initializing',
  'نشط': 'active',
  'انتهى': 'ended',
  'إيقاف': 'stopped',
  'قليل': 'shortly',
  'بغرفة': 'room',
  'محاولة': 'retry',
  'يوجد': 'exists',
  'مزايدات': 'bids',
  'أدخل': 'enter',
  'مزايدتك': 'yourBid',
  'انتظر': 'wait',
  'زايد': 'bid',
  'مزايد': 'bidder',
  'سجل': 'history',
  'مشارك': 'participant',
  'صاحب': 'owner',
  'المنتج': 'product',
  'ينتهي': 'ends',
  'الموافقة': 'approval',
  'العرض': 'offer',
  'الأعلى': 'highest',
  'أسواق': 'markets',
  'مميزة': 'featured',
  'عرض': 'show',
  'الكل': 'all',
  'مرحبًا': 'welcome',
  'الجارية': 'current',
  'البثوث': 'liveStreams',
  'أحدث': 'latest',
  'المنتجات': 'products',
  'رقم': 'number',
  'البث': 'liveStream',
  'صحيح': 'valid',
  'حدث': 'happened',
  'خطأ': 'error',
  'بانتظار': 'waiting',
  'بدء': 'start',
  'فيديو': 'video',
  'أضف': 'add',
  'تعليق': 'comment',
  'تغيير': 'change',
  'كلمة': 'password',
  'المرور': 'password',
  'عن': 'about',
  'التطبيق': 'app',
  'مشاركة': 'share',
  'حذف': 'delete',
  'مرحبا': 'hello',
  'صورة': 'image',
  'الملف': 'profile',
  'الشخصي': 'profile',
  'التقاط': 'capture',
  'اختيار': 'select',
  'المعرض': 'gallery',
  'نتائج': 'results',
  'للعثور': 'find',
  'بلدي': 'baladi',
  'نقش': 'naqsh',
  'حري': 'hari',
  'سواش': 'swash',
  'تعتيق': 'taateeq',
  'تصفية': 'filter',
  'الدولة': 'country',
  'السعودية': 'saudiArabia',
  'الإمارات': 'emirates',
  'البحرين': 'bahrain',
  'المنطقة': 'region',
  'الحمراء': 'alHamra',
  'الجهراء': 'jahra',
  'الفروانية': 'farwaniya',
  'حولي': 'hawalli',
  'المدينة': 'city',
  'الحي': 'district',
  'الجابرية': 'jabriya',
  'السالمية': 'salmiya',
  'الشويخ': 'shuwaikh',
  'الصليبخات': 'sulaibikhat',
  'نوع': 'type',
  'غنم': 'camel_market',
  'السلالة': 'breed',
  'ادخل': 'enter',
  'تطبيق': 'apply',
  'الفلتر': 'filter',
  'إزالة': 'remove',
  'حلاقة': 'barber',
  'بيطرة': 'vet',
  'ملحمة': 'butcher',
  'تاريخ': 'date',
  'النشر': 'publish',
  'الإعلان': 'ad',
  'التوصيل': 'delivery',
  'متاح': 'available',
  'المتجر': 'store',
  'البائع': 'seller',
  'مراسلة': 'message',
  'الرياض': 'riyadh',
  'منتجات': 'products',
  'بث': 'live',
  'معلومات': 'info',
  'الجوال': 'phone',
  'الموقع': 'location',
  'بروفايل': 'profile',
  'جدة': 'jeddah',
  'زيارة': 'visit',
  'السوق': 'market',
  'أعلاف': 'feed',
  'أدوية': 'medicine',
  'إشعارات': 'notifications',
  'صور': 'images',
  'مصدر': 'source',
  'الكاميرا': 'camera',
  'العنوان': 'title',
  'الوصف': 'description',
  'الابتدائي': 'initial',
  'الأدنى': 'minimum',
  'للمزايدة': 'bid',
  'مدة': 'duration',
  'النهاية': 'end',
  'إضافة': 'add',
  'المزيد': 'more',
  'إدارة': 'manage',
  'منتج': 'product',
  'منتجاتي': 'myProducts',
  'إجراءات': 'actions',
  'سريعة': 'quick',
  'مباشر': 'live',
  'مغلقة': 'closed',
  'استعداد': 'ready',
  'معاينة': 'preview',
  'عنوان': 'title',
  'ابدأ': 'start',
  'تجهيز': 'prepare',
  'متوقفة': 'stopped',
  'نصائح': 'tips',
  'تأكد': 'makeSure',
  'إنترنت': 'internet',
  'قوي': 'strong',
  'مستقر': 'stable',
  'اختر': 'choose',
  'مكانًا': 'place',
  'بإضاءة': 'lighting',
  'جيدة': 'good',
  'تحدث': 'speak',
  'بوضوح': 'clearly',
  'وبصوت': 'voice',
  'مسموع': 'audible',
  'أظهر': 'show',
  'للمشاهدين': 'viewers',
  'إدخال': 'enter',
  'يجب': 'must',
  'يكون': 'be',
  'أكبر': 'greater',
  'يساوي': 'equal',
  'التي': 'which',
  'تريد': 'want',
  'إضافتها': 'add',
  'ألبوم': 'album',
  'بيانات': 'data',
  'التصنيف': 'category',
  'العمر': 'age',
  'الوزن': 'weight',
  'التقريبي': 'approx',
  'كجم': 'kg',
  'المناسب': 'suitable',
  'لسوقك': 'yourMarket',
  'التعديلات': 'changes',
  'نشر': 'publish',
  'مستخدم': 'user',
  'المحفظة': 'wallet',
  'الفواتير': 'bills',
  'اشتراكي': 'mySubscription',
  'عنوان': 'title',
  'محفظتي': 'myWallet',
  'الرصيد': 'balance',
  'الكلي': 'total',
  'النقاط': 'points',
  'شحن': 'charge',
  'قيمة': 'value',
  'المراد': 'wanted',
  'شحنه': 'charge',
  'متابعة': 'continue',
  'وسيلة': 'method',
  'الدفع': 'payment',
  'اشتراك': 'subscription',
  'حالي': 'current',
  'باقة': 'plan',
  'مبلغ': 'amount',
  'مدى': 'lifetime',
  'الحياة': 'life',
  'كوبون': 'coupon',
  'الخصم': 'discount',
  'الهوية': 'id',
  'الأمامية': 'front',
  'الخلفية': 'back',
  'شخصية': 'personal',
  'الخانات': 'chars',
  'الأقل': 'least',
  'رقم': 'number',
  'الكويتي': 'kuwaiti',
  'أرقام': 'numbers',
  'بدون': 'without',
  'المقدمة': 'prefix',
  'صفر': 'zero',
  'بداية': 'start',
  'محلي': 'local',
  'الكويت': 'kuwait',
  'يبدأ': 'starts',
  'صالح': 'valid',
  'توثيق': 'verify',
  'الحساب': 'account',
  'نجاح': 'success',
  'الأقسام': 'categories',
  'قسم': 'category',
  'واتساب': 'whatsapp',
  'الإسطبل': 'stable',
  'النشطة': 'active',
  'المنتهية': 'ended',
}));

const translit = {
  ا: 'a', أ: 'a', إ: 'i', آ: 'a', ب: 'b', ت: 't', ث: 'th', ج: 'j', ح: 'h',
  خ: 'kh', د: 'd', ذ: 'th', ر: 'r', ز: 'z', س: 's', ش: 'sh', ص: 's',
  ض: 'd', ط: 't', ظ: 'z', ع: 'a', غ: 'gh', ف: 'f', ق: 'q', ك: 'k',
  ل: 'l', م: 'm', ن: 'n', ه: 'h', ة: 'h', و: 'w', ي: 'y', ى: 'a',
  ئ: 'y', ؤ: 'w', ء: '',
};

function fallbackWord(word) {
  return [...word].map((ch) => translit[ch] ?? ch).join('');
}

function toCamel(parts) {
  const clean = parts.filter(Boolean);
  if (!clean.length) return 'arabicText';
  return clean
    .map((part, index) => {
      const ascii = part.replace(/[^A-Za-z0-9]/g, '');
      if (!ascii) return '';
      if (index === 0) return ascii.charAt(0).toLowerCase() + ascii.slice(1);
      return ascii.charAt(0).toUpperCase() + ascii.slice(1);
    })
    .join('')
    .replace(/^[0-9]+/, 'value');
}

function nameFromValue(value, fallback) {
  const normalized = value
    .replace(/\$\{[^}]+\}/g, ' value ')
    .replace(/\$[A-Za-z_][A-Za-z0-9_]*/g, ' value ')
    .replace(/[٠-٩0-9]+/g, ' number ')
    .replace(/طھط§ط±ظٹط® ط§ظ„ظ†ظ‡ط§ظٹط©/g, 'تاريخ النهاية')
    .replace(/[^\u0621-\u064AA-Za-z0-9]+/g, ' ')
    .trim();

  const words = normalized.split(/\s+/).filter(Boolean);
  const parts = words.map((word) => wordMap.get(word) ?? fallbackWord(word));
  const name = toCamel(parts);
  return name || fallback;
}

function unique(name, used) {
  let candidate = name;
  let i = 2;
  while (used.has(candidate)) candidate = `${name}${i++}`;
  used.add(candidate);
  return candidate;
}

let appStrings = read(appStringsPath);
const files = walk(libDir);
const defs = [];

appStrings.replace(/static\s+const\s+String\s+([^\s=]+)\s*=\s*'([\s\S]*?)';/g, (full, name, value) => {
  defs.push({ name, value });
  return full;
});

appStrings.replace(/static\s+String\s+([^\s(]+)\(([^)]*)\)\s*=>\s*'([\s\S]*?)';/g, (full, name, args, value) => {
  defs.push({ name, value });
  return full;
});

const used = new Set();
const replacements = new Map();
for (const def of defs) {
  const validAscii = /^[A-Za-z_][A-Za-z0-9_]*$/.test(def.name);
  const next = unique(validAscii ? def.name : nameFromValue(def.value, 'arabicText'), used);
  if (next !== def.name) replacements.set(def.name, next);
}

function replaceAll(source) {
  let next = source;
  for (const [oldName, newName] of replacements) {
    const refPattern = new RegExp(`AppStrings\\.${escapeRegExp(oldName)}(?=[^A-Za-z0-9_\\u0621-\\u064A]|$)`, 'g');
    next = next.replace(refPattern, `AppStrings.${newName}`);
    const defPattern = new RegExp(`(static\\s+(?:const\\s+)?String\\s+)${escapeRegExp(oldName)}(?=[\\s=(])`, 'g');
    next = next.replace(defPattern, `$1${newName}`);
  }
  return next;
}

appStrings = replaceAll(appStrings);

for (const file of files) {
  const source = read(file);
  const next = replaceAll(source);
  if (next !== source) write(file, next);
}

write(appStringsPath, appStrings);
console.log(`Converted ${replacements.size} keys to ASCII.`);
