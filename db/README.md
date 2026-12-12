# تعريف قاعدة البيانات (schema only)

تصدير **قراءة فقط** من كتالوج قاعدة البيانات الحيّة على مشروع Supabase `uapxrroqnakmmagciebt`.
مفيش أي صف بيانات هنا، ومفيش أي مفتاح أو سر أو connection string.

| الملف | المحتوى |
| --- | --- |
| `01-extensions.sql` | الإضافات (extensions) المثبّتة ونسخها |
| `02-schema.sql` | الـschemas والجداول وأعمدتها وأنواعها وقيمها الافتراضية، الـprimary/foreign/unique/check constraints، الفهارس، تفعيل RLS، وتعليقات الجداول |
| `03-functions.sql` | تعريف كل الدوال (public وsec وprivate_bak) كما هي في قاعدة البيانات (`pg_get_functiondef`) |
| `04-triggers.sql` | كل التريجرز وتعريفها |
| `05-policies.sql` | سياسات RLS (الاسم، الأمر، الأدوار، شرط USING وWITH CHECK) |
| `06-grants.sql` | الصلاحيات الممنوحة للأدوار على الجداول والدوال |

## ملاحظات

- الترتيب مقصود: extensions ← schema ← functions ← triggers ← policies ← grants.
- الفهارس اللي بتعملها القيود (زي `*_pkey`) مش مكرّرة في `02-schema.sql` لأنها بتتعمل تلقائيًا مع القيد.
- صلاحيات مالك الكائنات (`postgres`) مستبعدة لأنها ضمنية.
- صلاحيات الدوال مكتوبة على مستوى الـschema (`on all functions in schema`) لتجنّب لبس الـoverloads.
- الجداول `app_secrets` (أعمدة `k`,`v`) معرّفة هنا كشكل فقط؛ قيمها (VAPID keys، أسرار الدفع/الإشعارات) **مش** في الريبو.
- **تنقيح واحد مقصود:** في `03-functions.sql` الإيميل الشخصي لصاحب المنصّة (اللي بيستخدمه شرط الـallowlist في دالة اعتماد العضويات) اتحوّل لـ`<platform-owner-email>` قبل النشر العام. ده الفرق الوحيد بين الملفات والداتابيز الحيّة.
