# ⚕ هيرميس على أندرويد

[![License: Apache 2.0](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](LICENSE)
[![Platform: Android](https://img.shields.io/badge/Platform-Android-green.svg)](https://github.com/leecoin06-commits/hermes-agent-android)
[![Termux](https://img.shields.io/badge/Termux-مطلوب-brightgreen)](https://termux.dev/)

**شغّل وكيل [هيرميس](https://github.com/NousResearch/hermes-agent) الذكي — الوكيل ذاتي التطوير من [Nous Research](https://nousresearch.com) — مباشرةً على هاتفك الأندرويد عبر Termux.**

> متوفر أيضاً بـ: [English](README.md)

---

## 📱 ما هذا المشروع؟

هذا المستودع يوفر كل ما تحتاجه لتثبيت وتشغيل **وكيل هيرميس** على هاتف أندرويد باستخدام Termux. يحتوي على سكريبت تثبيت مخصص، تصحيحات خاصة بأندرويد، وأدلة خطوة بخطوة بالعربية والإنجليزية.

وكيل هيرميس هو وكيل ذكاء اصطناعي ذاتي التطوير:
- يتعلم من التجارب وينشئ مهاراته الخاصة
- يعمل مع أي نموذج لغوي (OpenAI، Anthropic، OpenRouter، NVIDIA NIM، Ollama محلي...)
- يتصل بتيليغرام، ديسكورد، سلاك، واتساب، سيغنال
- يشغّل أتمتة مجدولة (cron)
- يمتلك ذاكرة طويلة المدى واستدعاء عبر الجلسات

والآن يعمل على هاتفك. بدون حاجة للابتوب أو VPS.

---

## ⚡ تثبيت سريع (أمر واحد)

تأكد من تثبيت [Termux](https://f-droid.org/packages/com.termux/) من F-Droid، ثم نفّذ:

```bash
curl -fsSL https://raw.githubusercontent.com/leecoin06-commits/hermes-agent-android/main/install-android.sh | bash
```

هذا الأمر الواحد سيقوم بـ:
1. ✅ تثبيت جميع الحزم النظامية المطلوبة
2. ✅ استنساخ مستودع Hermes Agent
3. ✅ إنشاء بيئة Python افتراضية
4. ✅ تطبيق التصحيحات الخاصة بأندرويد
5. ✅ تجميع وتثبيت جميع الاعتماديات
6. ✅ جعل أمر `hermes` متاحاً على مسار Termux

⚠️ **التثبيت يستغرق 10–30 دقيقة** لأن بعض الحزم الأساسية (pydantic-core، cryptography، uvloop) تُجمّع من شيفرات Rust/C المصدرية على معالج ARM في هاتفك.

---

## 📋 المتطلبات

| المتطلب | ملاحظات |
|---------|---------|
| **Termux** | ثبته من [F-Droid](https://f-droid.org/packages/com.termux/) (وليس Google Play — النسخة قديمة) |
| **أندرويد 7+** | يعمل على أندرويد 7 أو أحدث |
| **~3 جيجابايت مساحة حرة** | للمستودع + البيئة الافتراضية + الحزم المترجمة |
| **اتصال إنترنت** | لاستنساخ وتحزيل الحزم |
| **4 جيجابايت RAM+** | مُوصى به لتجميع الحزم بسلاسة |

---

## 🚀 بعد التثبيت

### 1. الإعداد الأولي

```bash
hermes setup
```

معالج تفاعلي يساعدك في ضبط:
- مزود النموذج اللغوي ومفاتيح API
- النموذج الافتراضي
- تفضيلات الأدوات

### 2. اختيار النموذج

```bash
hermes model
```

اختر من بين:
- **Nous Portal** — وصول مجاني لنماذج Hermes، بدون مفتاح API
- **OpenRouter** — 200+ نموذج، ادفع حسب الاستخدام
- **OpenAI** / **Anthropic** — بمفاتيح API الخاصة بك
- **Ollama محلي** — شغّل النماذج محلياً على هاتفك (يتطلب تثبيت Ollama منفصلاً)

### 3. بدء المحادثة (CLI)

```bash
hermes
```

يفتح واجهة طرفية متكاملة مع:
- تحرير متعدد الأسطر
- إكمال تلقائي للأوامر
- مخرجات أدوات متدفقة
- سجل المحادثات

### 4. إعداد بوابة تيليغرام

```bash
hermes gateway setup
```

اضبط توكن بوت تيليغرام (من [@BotFather](https://t.me/BotFather))، ثم:

```bash
hermes gateway run
```

⚠️ **إذا كنت تشغّل OpenClaw أو وكيلاً آخر**، استخدم توكن بوت تيليغرام مختلف لتجنب التعارض.

---

## 🛠 التثبيت اليدوي (خطوة بخطوة)

إذا لم يعمل سكريبت التثبيت التلقائي، اتبع هذه الخطوات:

### الخطوة 1: تثبيت Termux والحزم النظامية

```bash
pkg update
pkg install -y git python clang rust make pkg-config libffi openssl nodejs ripgrep ca-certificates curl
pkg install -y python-psutil
```

### الخطوة 2: استنساخ Hermes Agent

```bash
mkdir -p ~/.hermes
git clone --recurse-submodules https://github.com/NousResearch/hermes-agent.git ~/.hermes/hermes-agent
cd ~/.hermes/hermes-agent
```

### الخطوة 3: إنشاء البيئة الافتراضية

```bash
python -m venv venv
source venv/bin/activate
pip install --upgrade pip setuptools wheel
pip install maturin
```

### الخطوة 4: ربط psutil النظامي بالبيئة الافتراضية

```bash
VENV_SITE=$(python -c "import site; print(site.getsitepackages()[0])")
echo "/data/data/com.termux/files/usr/lib/python3.13/site-packages" > "$VENV_SITE/system-site.pth"
```

### الخطوة 5: تعديل pyproject.toml

```bash
sed -i 's/"psutil>=5.9.0,<8",/# "psutil>=5.9.0,<8", # Termux يوفر python-psutil/' pyproject.toml
```

### الخطوة 6: تثبيت Hermes

```bash
export ANDROID_API_LEVEL="$(getprop ro.build.version.sdk)"
pip install -e '.[termux-all]' -c constraints-termux.txt
```

### الخطوة 7: جعل `hermes` متاحاً في المسار

```bash
ln -sf ~/.hermes/hermes-agent/venv/bin/hermes $PREFIX/bin/hermes
```

### الخطوة 8: التحقق

```bash
hermes version
hermes doctor
```

---

## 📁 هيكل المستودع

```
hermes-agent-android/
├── README.md                  ← الدليل الإنجليزي
├── README.ar.md               ← الدليل العربي (أنت هنا)
├── install-android.sh         ← سكريبت التثبيت (أمر واحد)
├── patches/
│   ├── README.md              ← توثيق التصحيحات
│   └── psutil-android.patch   ← تصحيح اعتمادية psutil
├── docs/
│   ├── troubleshooting.md     ← المشاكل الشائعة وحلولها
│   └── telegram-setup.md      ← دليل إعداد بوت تيليغرام
└── assets/
    └── banner.png             ← شعار المستودع
```

---

## 🐛 المشاكل المعروفة وحلولها

### خطأ ربط ffmpeg

```
CANNOT LINK EXECUTABLE "ffmpeg": cannot locate symbol "x265_api_get_215"
```

**التأثير:** قد لا تعمل ميزة تحويل الصوت (TTS/voice). الوكيل الأساسي و CLI ومراسلة تيليغرام تعمل بشكل طبيعي.

**الإصلاح (إذا لزم):**
```bash
pkg upgrade
# إذا استمر العطل، أزل وأعد التثبيت:
dpkg --remove --force-depends ffmpeg
pkg install ffmpeg
```

### وقت التجميع الطويل

التثبيت الأول يستغرق 10–30 دقيقة لأن حزماً مثل `pydantic-core` (Rust) و `cryptography` (C/Rust) و `uvloop` (Cython) وغيرها تُجمّع من الشيفرات المصدرية على معالج ARM بهاتفك.

التشغيلات اللاحقة تستفيد من الذاكرة المؤقتة (cache) وتكون أسرع بكثير.

### عمليات Termux الخلفية

قد يعلّق أندرويد عمليات Termux الخلفية. لتشغيل مستمر للبوابة:

- استخدم قفل الاستيقاظ: `termux-wake-lock`
- أو أبقِ Termux في وضع تقسيم الشاشة / صورة داخل صورة
- أو استخدم Termux:Boot للتشغيل التلقائي عند إعادة تشغيل الهاتف

### أدوات المتصفح

أداة التشغيل الآلي للمتصفح (Playwright) لا تُثبّت في مسار أندرويد. أدوات المتصفح على أندرويد تجريبية حالياً.

### تحويل الصوت محلياً

التحويل المحلي عبر `faster-whisper` غير متاح (ctranslate2 لا تنشر حزماً لأندرويد). استخدم التحويل السحابي بدلاً من ذلك:
- Groq Whisper (اضبط `GROQ_API_KEY`)
- OpenAI Whisper (اضبط `VOICE_TOOLS_OPENAI_KEY`)

---

## 🔄 التعايش مع OpenClaw

يمكنك تشغيل كل من Hermes Agent و **OpenClaw** على نفس الهاتف. المفتاح هو استخدام توكنات بوت تيليغرام مختلفة:

| الوكيل | البوت | الطريقة |
|--------|-------|---------|
| **Hermes Agent** | بوت #1 | `hermes gateway setup` ← استخدم توكن من @BotFather |
| **OpenClaw** | بوت #2 | اضبط في إعدادات OpenClaw ← استخدم توكن مختلف |

مع توكنات منفصلة، يعمل كلا الوكيلين معاً دون تعارض.

---

## 📚 مصادر إضافية

- [توثيق Hermes Agent الرسمي](https://hermes-agent.nousresearch.com/docs/)
- [مستودع Hermes Agent](https://github.com/NousResearch/hermes-agent)
- [موقع Nous Research](https://nousresearch.com)
- [موقع Termux الرسمي](https://termux.dev/)
- [Termux على F-Droid](https://f-droid.org/packages/com.termux/)

---

## 🤝 المساهمة

وجدت مشكلة على أندرويد؟ لديك حل لمشكلة خاصة بجهاز معين؟ المساهمات مرحب بها!

1. قم بعمل fork للمستودع
2. أنشئ فرعاً للميزة
3. أرسل PR مع وصف واضح

---

## 📝 الرخصة

هذا المستودع مرخص تحت Apache 2.0. Hermes Agent نفسه أيضاً Apache 2.0 (راجع [الرخصة](https://github.com/NousResearch/hermes-agent/blob/main/LICENSE)).

---

**صُنع بـ ☕ من مجتمع وكلاء أندرويد** — لأن وكلاء الذكاء الاصطناعي ينبغي ألا تحتاج لابتوب.
