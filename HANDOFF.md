# وجود — Engineering Handoff Brief (النسخة الكاملة بالبيانات الحقيقية)

> هذا الملف هو المرجع الكامل لبناء النسخة الإنتاجية من منصة **وجود** (Wujood). يتضمن: بيانات Supabase الحقيقية، سكيما قاعدة البيانات الكاملة بدون اختصار، سياسات RLS كاملة، سكريبت بذر البيانات، ترتيب البناء، ومعايير القبول.

---

## 1. السياق

**وجود** منصة SaaS تتيح للمكاتب والشركات المهنية إنشاء موقع إلكتروني احترافي خاص بهم وإدارته بأنفسهم دون أي خبرة تقنية. كل مكتب يحصل على موقع مستقل برابط أو دومين خاص، يختار شكله من مجموعة قوالب متنوعة، ويدير محتواه كاملاً من داشبورد خاص به.

**المنصة تُدار من قِبل مالك واحد** (Super Admin) يُفعّل الحسابات يدوياً بعد استلام التحويل البنكي عبر واتساب. **لا يوجد نظام دفع إلكتروني** — كل شيء يدوي من جهة الأدمن. هذا قرار محسوم لا يتغير في هذه المرحلة.

---

## 2. الـ UI Prototype — موجود بالكامل

في هذا المستودع يوجد prototype عالي الدقة لكامل الـ UI بـ React + JSX (مرئي عبر `index.html`). **هذا مرجعك البصري الرئيسي** — كل شاشة وكل مكوّن مرسوم. مهمتك هي تحويله إلى تطبيق Next.js إنتاجي.

**هيكل ملفات الـ Prototype:**
```
index.html                          # نقطة الدخول، تحمّل React + Babel + كل المكوّنات
styles.css                          # design tokens، colors، type، components atoms
src/
  icons.jsx                         # كل الأيقونات SVG (للنقل لـ lucide-react)
  data.jsx                          # mock data — استبدله بـ Supabase queries
  atoms.jsx                         # Logo, Btn, Card, Badge, Toggle, Input, ... — للنقل لـ shadcn
  app.jsx                           # hash router — استبدله بـ Next.js App Router
  views/
    landing.jsx                     # الصفحة التسويقية للمنصة
    auth.jsx                        # تسجيل الدخول (مكتب / أدمن)
    tenant.jsx                      # داشبورد المكتب (11 صفحة)
    admin.jsx                       # داشبورد الأدمن (6 صفحات)
    publicSite.jsx                  # router للقوالب
    themeBuilder.jsx                # محرر القوالب المرئي
    templates/                      # 5 قوالب جاهزة
      classic.jsx                   # كلاسيكي بني + ذهبي
      heritage.jsx                  # تراثي سعودي طيني
      luxury.jsx                    # داكن + ذهبي
      minimal.jsx                   # أبيض + مساحات
      studio.jsx                    # غير متماثل + ساج
```

---

## 3. المكدس التقني — قرارات محسومة لا تتغير

| المكوّن | الاختيار | السبب |
|---|---|---|
| Framework | **Next.js 14 + App Router** | SSR + توجيه متعدد المستأجرين |
| قاعدة البيانات | **Supabase (Postgres)** | RLS مدمج + Auth + Storage |
| المصادقة | **Supabase Auth** | يربط مع DB بشكل أصلي |
| التخزين | **Supabase Storage** | حدود لكل مكتب، سياسات أمان |
| التنسيق | **Tailwind CSS + shadcn/ui** | shadcn للداشبورد فقط؛ Tailwind المجرد للقوالب |
| الاستضافة | **Vercel** | Wildcard Domains + Middleware |
| الإيميلات | **Resend** | عربي ممتاز + DX جيد |
| اللغة | **TypeScript** | في كل مكان بدون استثناء |

**قواعد صارمة لا تُكسر:**
- shadcn/ui للداشبورد فقط — لا تستخدمه أبداً داخل القوالب العامة
- كل الصور والملفات عبر Supabase Storage حصراً — لا روابط خارجية مباشرة
- الـ `slug` لا يتغير بعد الإنشاء (يكسر روابط Google والشيرات)
- **كل query تمر عبر `tenant_id`** بدون أي استثناء
- لا تسجيل ذاتي للمكاتب — الأدمن فقط ينشئ الحسابات
- لا دفع إلكتروني في هذه المرحلة
- Server Components أولاً، Client Components عند الحاجة فقط
- كل mutation تمر عبر Server Actions
- RLS في Supabase هي خط الدفاع الأول دائماً

---

## 4. أنواع المستخدمين

| النوع | الوصف | الصلاحيات |
|---|---|---|
| **Public Visitor** | يتصفح موقع المكتب، لا حساب | يقرأ المحتوى العام للمكاتب النشطة فقط |
| **Tenant Owner/Editor** | صاحب المكتب | يرى ويعدل بياناته فقط — RLS تمنعه من رؤية بيانات مكتب آخر |
| **Super Admin** | مالك المنصة | يقرأ ويعدل كل شيء — يُتحقق منه عبر `is_admin()` في Postgres |

---

## 5. متغيرات البيئة — القيم الحقيقية

```env
# Supabase — مشروع وجود الإنتاجي
# Project Ref: yikgyugotreprbtaimzm
NEXT_PUBLIC_SUPABASE_URL=https://yikgyugotreprbtaimzm.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=<anon_key_from_supabase_dashboard>
SUPABASE_SERVICE_ROLE_KEY=<service_role_key_from_supabase_dashboard>

# الدومين الأساسي
NEXT_PUBLIC_ROOT_DOMAIN=wujood.sa

# Resend للإيميلات
RESEND_API_KEY=re_xxxxxxxxxxxx
RESEND_FROM_EMAIL=noreply@wujood.sa

# واتساب الدعم
WHATSAPP_SUPPORT_NUMBER=+966500000000
```

> **ملاحظة:** `SUPABASE_SERVICE_ROLE_KEY` للاستخدام في Server-side فقط. لا تضعه في أي client bundle.

---

## 6. حسابات Supabase الموجودة — البيانات الحقيقية

### حساب الأدمن (Super Admin)
```
Email      : ziyadadmin@wujood.com
Password   : <تواصل مع صاحب المشروع للحصول على كلمة المرور>
User ID    : 7a01761f-13b6-4471-b4cd-35ffd5cb70fb
أُنشئ في  : 2026-05-27T16:30:51Z
```
> يجب إضافة هذا الـ user_id في جدول `admin_users` بعد تشغيل migration.sql

### المكاتب التجريبية
البيانات التجريبية الكاملة (12 مكتب + مشاريع + خدمات + ...) موجودة في ملف `migration.sql` — شغّله في Supabase SQL Editor لتعبئة قاعدة البيانات كاملاً.

---

## 7. سكيما قاعدة البيانات الكاملة

### `tenants` (المكاتب)
```sql
CREATE TABLE public.tenants (
  id               UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  slug             TEXT        UNIQUE NOT NULL,
  name_ar          TEXT        NOT NULL,
  name_en          TEXT,
  custom_domain    TEXT        UNIQUE,
  logo_url         TEXT,
  cover_url        TEXT,
  about_ar         TEXT,
  about_en         TEXT,
  phone            TEXT,
  whatsapp         TEXT,
  email            TEXT,
  address_ar       TEXT,
  address_en       TEXT,
  maps_url         TEXT,
  social           JSONB       NOT NULL DEFAULT '{}'::jsonb,
  video_url        TEXT,
  whatsapp_note    TEXT,
  sector           TEXT        NOT NULL,
  current_template TEXT        NOT NULL DEFAULT 'modern',
  theme_config     JSONB,
  is_active        BOOLEAN     NOT NULL DEFAULT true,
  plan             TEXT        NOT NULL DEFAULT 'basic',
  starts_at        TIMESTAMPTZ,
  ends_at          TIMESTAMPTZ,
  created_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at       TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX tenants_slug_idx           ON public.tenants (slug);
CREATE INDEX tenants_custom_domain_idx  ON public.tenants (custom_domain) WHERE custom_domain IS NOT NULL;
CREATE INDEX tenants_active_ends_idx    ON public.tenants (is_active, ends_at);
```

### `tenant_users` (ربط الحساب بالمكتب)
```sql
CREATE TABLE public.tenant_users (
  id          UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id   UUID        NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
  user_id     UUID        NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  role        TEXT        NOT NULL DEFAULT 'owner',
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (tenant_id, user_id)
);

CREATE INDEX tenant_users_user_id_idx ON public.tenant_users (user_id);
```

### `projects`
```sql
CREATE TABLE public.projects (
  id              UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id       UUID        NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
  title_ar        TEXT        NOT NULL,
  title_en        TEXT,
  description_ar  TEXT,
  description_en  TEXT,
  category        TEXT,
  location        TEXT,
  year            INT,
  cover_url       TEXT,
  display_order   INT         NOT NULL DEFAULT 0,
  is_featured     BOOLEAN     NOT NULL DEFAULT false,
  price           NUMERIC,
  area_sqm        NUMERIC,
  status          TEXT,
  rooms           INT,
  bathrooms       INT,
  tags            TEXT[],
  deleted_at      TIMESTAMPTZ,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX projects_tenant_deleted_idx  ON public.projects (tenant_id, deleted_at);
CREATE INDEX projects_tenant_featured_idx ON public.projects (tenant_id, is_featured) WHERE deleted_at IS NULL;
```

### `project_images`
```sql
CREATE TABLE public.project_images (
  id            UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id    UUID        NOT NULL REFERENCES public.projects(id) ON DELETE CASCADE,
  tenant_id     UUID        NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
  url           TEXT        NOT NULL,
  display_order INT         NOT NULL DEFAULT 0,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX project_images_project_order_idx ON public.project_images (project_id, display_order);
```

### `content_blocks` (الخدمات + المميزات)
```sql
CREATE TABLE public.content_blocks (
  id            UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id     UUID        NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
  type          TEXT        NOT NULL,
  title         TEXT        NOT NULL,
  description   TEXT,
  icon          TEXT,
  display_order INT         NOT NULL DEFAULT 0,
  is_published  BOOLEAN     NOT NULL DEFAULT true,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX content_blocks_tenant_type_idx ON public.content_blocks (tenant_id, type, is_published);
```

### `tenant_stats`
```sql
CREATE TABLE public.tenant_stats (
  id            UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id     UUID        NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
  value         NUMERIC     NOT NULL,
  prefix        TEXT,
  suffix        TEXT,
  label         TEXT        NOT NULL,
  display_order INT         NOT NULL DEFAULT 0
);

CREATE INDEX tenant_stats_tenant_order_idx ON public.tenant_stats (tenant_id, display_order);
```

### `tenant_testimonials`
```sql
CREATE TABLE public.tenant_testimonials (
  id            UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id     UUID        NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
  client_name   TEXT        NOT NULL,
  client_role   TEXT,
  text          TEXT        NOT NULL,
  rating        SMALLINT    CHECK (rating BETWEEN 1 AND 5),
  display_order INT         NOT NULL DEFAULT 0,
  is_published  BOOLEAN     NOT NULL DEFAULT true
);

CREATE INDEX tenant_testimonials_tenant_idx ON public.tenant_testimonials (tenant_id, is_published);
```

### `tenant_faqs`
```sql
CREATE TABLE public.tenant_faqs (
  id            UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id     UUID        NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
  question      TEXT        NOT NULL,
  answer        TEXT        NOT NULL,
  display_order INT         NOT NULL DEFAULT 0,
  is_published  BOOLEAN     NOT NULL DEFAULT true
);

CREATE INDEX tenant_faqs_tenant_idx ON public.tenant_faqs (tenant_id, is_published);
```

### `subscription_logs`
```sql
CREATE TABLE public.subscription_logs (
  id           UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id    UUID        NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
  action       TEXT        NOT NULL,
  plan         TEXT        NOT NULL,
  amount       NUMERIC,
  notes        TEXT,
  performed_by UUID        REFERENCES auth.users(id),
  performed_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX subscription_logs_tenant_at_idx ON public.subscription_logs (tenant_id, performed_at DESC);
```

### `admin_users`
```sql
CREATE TABLE public.admin_users (
  user_id    UUID        PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
```

### `custom_themes`
```sql
CREATE TABLE public.custom_themes (
  id            UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  name_ar       TEXT        NOT NULL,
  name_en       TEXT,
  description   TEXT,
  preview_url   TEXT,
  config        JSONB       NOT NULL,
  required_plan TEXT        NOT NULL DEFAULT 'pro',
  visibility    TEXT        NOT NULL DEFAULT 'public',
  is_active     BOOLEAN     NOT NULL DEFAULT true,
  created_by    UUID        REFERENCES auth.users(id),
  created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
```

### `custom_theme_tenants`
```sql
CREATE TABLE public.custom_theme_tenants (
  theme_id    UUID        NOT NULL REFERENCES public.custom_themes(id) ON DELETE CASCADE,
  tenant_id   UUID        NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
  assigned_by UUID        REFERENCES auth.users(id),
  assigned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  PRIMARY KEY (theme_id, tenant_id)
);
```

### `visitor_events`
```sql
CREATE TABLE public.visitor_events (
  id             BIGSERIAL   PRIMARY KEY,
  tenant_id      UUID        NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
  path           TEXT        NOT NULL,
  referrer_host  TEXT,
  device_type    TEXT,
  country_code   TEXT,
  user_agent_hash TEXT,
  created_at     TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX visitor_events_tenant_at_idx ON public.visitor_events (tenant_id, created_at DESC);
```

---

## 8. Functions والـ Triggers الكاملة

```sql
-- دالة is_admin() لفحص صلاحيات الأدمن
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.admin_users
    WHERE user_id = auth.uid()
  );
$$;

-- دالة منع تغيير الـ slug بعد الإنشاء
CREATE OR REPLACE FUNCTION public.prevent_slug_change()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  IF NEW.slug IS DISTINCT FROM OLD.slug THEN
    RAISE EXCEPTION 'لا يمكن تغيير slug بعد الإنشاء — يكسر الروابط المحفوظة';
  END IF;
  RETURN NEW;
END;
$$;

-- Trigger على جدول tenants لمنع تغيير الـ slug
CREATE TRIGGER tenants_slug_immutable
  BEFORE UPDATE ON public.tenants
  FOR EACH ROW
  EXECUTE FUNCTION public.prevent_slug_change();

-- دالة updated_at تلقائي
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$;

-- Trigger على tenants
CREATE TRIGGER tenants_updated_at
  BEFORE UPDATE ON public.tenants
  FOR EACH ROW
  EXECUTE FUNCTION public.set_updated_at();

-- Trigger على projects
CREATE TRIGGER projects_updated_at
  BEFORE UPDATE ON public.projects
  FOR EACH ROW
  EXECUTE FUNCTION public.set_updated_at();
```

---

## 9. Row-Level Security — كل الجداول بدون اختصار

**فعّل RLS على كل الجداول أولاً:**
```sql
ALTER TABLE public.tenants              ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tenant_users         ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.projects             ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.project_images       ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.content_blocks       ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tenant_stats         ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tenant_testimonials  ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tenant_faqs          ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.subscription_logs    ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.admin_users          ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.custom_themes        ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.custom_theme_tenants ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.visitor_events       ENABLE ROW LEVEL SECURITY;
```

### سياسات `tenants`
```sql
-- الزوار يقرؤون المكاتب النشطة غير المنتهية فقط
CREATE POLICY "tenants_public_read_active"
  ON public.tenants
  FOR SELECT
  USING (is_active = true AND ends_at > NOW());

-- المكتب يقرأ بياناته الخاصة (حتى لو انتهى اشتراكه — ليرى حالته في الداشبورد)
CREATE POLICY "tenants_tenant_read_own"
  ON public.tenants
  FOR SELECT
  USING (
    id IN (
      SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()
    )
  );

-- المكتب يعدّل بياناته الخاصة فقط
CREATE POLICY "tenants_tenant_update_own"
  ON public.tenants
  FOR UPDATE
  USING (
    id IN (
      SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()
    )
  )
  WITH CHECK (
    id IN (
      SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()
    )
  );

-- الأدمن كامل الصلاحيات
CREATE POLICY "tenants_admin_all"
  ON public.tenants
  FOR ALL
  USING (public.is_admin())
  WITH CHECK (public.is_admin());
```

### سياسات `tenant_users`
```sql
-- المكتب يرى سجلات ربطه الخاصة
CREATE POLICY "tenant_users_tenant_read_own"
  ON public.tenant_users
  FOR SELECT
  USING (user_id = auth.uid());

-- الأدمن كامل الصلاحيات
CREATE POLICY "tenant_users_admin_all"
  ON public.tenant_users
  FOR ALL
  USING (public.is_admin())
  WITH CHECK (public.is_admin());
```

### سياسات `projects`
```sql
-- الزوار يقرؤون مشاريع المكاتب النشطة غير المحذوفة
CREATE POLICY "projects_public_read"
  ON public.projects
  FOR SELECT
  USING (
    deleted_at IS NULL
    AND tenant_id IN (
      SELECT id FROM public.tenants WHERE is_active = true AND ends_at > NOW()
    )
  );

-- المكتب كامل الصلاحيات على مشاريعه
CREATE POLICY "projects_tenant_crud_own"
  ON public.projects
  FOR ALL
  USING (
    tenant_id IN (
      SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()
    )
  )
  WITH CHECK (
    tenant_id IN (
      SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()
    )
  );

-- الأدمن كامل الصلاحيات
CREATE POLICY "projects_admin_all"
  ON public.projects
  FOR ALL
  USING (public.is_admin())
  WITH CHECK (public.is_admin());
```

### سياسات `project_images`
```sql
-- الزوار يقرؤون صور المشاريع للمكاتب النشطة
CREATE POLICY "project_images_public_read"
  ON public.project_images
  FOR SELECT
  USING (
    tenant_id IN (
      SELECT id FROM public.tenants WHERE is_active = true AND ends_at > NOW()
    )
  );

-- المكتب كامل الصلاحيات على صور مشاريعه
CREATE POLICY "project_images_tenant_crud_own"
  ON public.project_images
  FOR ALL
  USING (
    tenant_id IN (
      SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()
    )
  )
  WITH CHECK (
    tenant_id IN (
      SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()
    )
  );

-- الأدمن كامل الصلاحيات
CREATE POLICY "project_images_admin_all"
  ON public.project_images
  FOR ALL
  USING (public.is_admin())
  WITH CHECK (public.is_admin());
```

### سياسات `content_blocks`
```sql
-- الزوار يقرؤون الكتل المنشورة للمكاتب النشطة
CREATE POLICY "content_blocks_public_read"
  ON public.content_blocks
  FOR SELECT
  USING (
    is_published = true
    AND tenant_id IN (
      SELECT id FROM public.tenants WHERE is_active = true AND ends_at > NOW()
    )
  );

-- المكتب كامل الصلاحيات على كتله
CREATE POLICY "content_blocks_tenant_crud_own"
  ON public.content_blocks
  FOR ALL
  USING (
    tenant_id IN (
      SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()
    )
  )
  WITH CHECK (
    tenant_id IN (
      SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()
    )
  );

-- الأدمن كامل الصلاحيات
CREATE POLICY "content_blocks_admin_all"
  ON public.content_blocks
  FOR ALL
  USING (public.is_admin())
  WITH CHECK (public.is_admin());
```

### سياسات `tenant_stats`
```sql
-- الزوار يقرؤون إحصاءات المكاتب النشطة
CREATE POLICY "tenant_stats_public_read"
  ON public.tenant_stats
  FOR SELECT
  USING (
    tenant_id IN (
      SELECT id FROM public.tenants WHERE is_active = true AND ends_at > NOW()
    )
  );

-- المكتب كامل الصلاحيات على إحصاءاته
CREATE POLICY "tenant_stats_tenant_crud_own"
  ON public.tenant_stats
  FOR ALL
  USING (
    tenant_id IN (
      SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()
    )
  )
  WITH CHECK (
    tenant_id IN (
      SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()
    )
  );

-- الأدمن كامل الصلاحيات
CREATE POLICY "tenant_stats_admin_all"
  ON public.tenant_stats
  FOR ALL
  USING (public.is_admin())
  WITH CHECK (public.is_admin());
```

### سياسات `tenant_testimonials`
```sql
-- الزوار يقرؤون الشهادات المنشورة للمكاتب النشطة
CREATE POLICY "tenant_testimonials_public_read"
  ON public.tenant_testimonials
  FOR SELECT
  USING (
    is_published = true
    AND tenant_id IN (
      SELECT id FROM public.tenants WHERE is_active = true AND ends_at > NOW()
    )
  );

-- المكتب كامل الصلاحيات على شهاداته
CREATE POLICY "tenant_testimonials_tenant_crud_own"
  ON public.tenant_testimonials
  FOR ALL
  USING (
    tenant_id IN (
      SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()
    )
  )
  WITH CHECK (
    tenant_id IN (
      SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()
    )
  );

-- الأدمن كامل الصلاحيات
CREATE POLICY "tenant_testimonials_admin_all"
  ON public.tenant_testimonials
  FOR ALL
  USING (public.is_admin())
  WITH CHECK (public.is_admin());
```

### سياسات `tenant_faqs`
```sql
-- الزوار يقرؤون الأسئلة المنشورة للمكاتب النشطة
CREATE POLICY "tenant_faqs_public_read"
  ON public.tenant_faqs
  FOR SELECT
  USING (
    is_published = true
    AND tenant_id IN (
      SELECT id FROM public.tenants WHERE is_active = true AND ends_at > NOW()
    )
  );

-- المكتب كامل الصلاحيات على أسئلته
CREATE POLICY "tenant_faqs_tenant_crud_own"
  ON public.tenant_faqs
  FOR ALL
  USING (
    tenant_id IN (
      SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()
    )
  )
  WITH CHECK (
    tenant_id IN (
      SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()
    )
  );

-- الأدمن كامل الصلاحيات
CREATE POLICY "tenant_faqs_admin_all"
  ON public.tenant_faqs
  FOR ALL
  USING (public.is_admin())
  WITH CHECK (public.is_admin());
```

### سياسات `subscription_logs`
```sql
-- المكتب يقرأ سجل اشتراكه فقط (لا يكتب — الكتابة للأدمن فقط)
CREATE POLICY "subscription_logs_tenant_read_own"
  ON public.subscription_logs
  FOR SELECT
  USING (
    tenant_id IN (
      SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()
    )
  );

-- الأدمن كامل الصلاحيات
CREATE POLICY "subscription_logs_admin_all"
  ON public.subscription_logs
  FOR ALL
  USING (public.is_admin())
  WITH CHECK (public.is_admin());
```

### سياسات `admin_users`
```sql
-- الأدمن فقط يرى ويدير جدول الأدمنز
CREATE POLICY "admin_users_admin_only"
  ON public.admin_users
  FOR ALL
  USING (public.is_admin())
  WITH CHECK (public.is_admin());
```

### سياسات `custom_themes`
```sql
-- الزوار والمكاتب يقرؤون القوالب العامة النشطة
CREATE POLICY "custom_themes_public_read"
  ON public.custom_themes
  FOR SELECT
  USING (visibility = 'public' AND is_active = true);

-- المكاتب تقرأ القوالب المخصصة لها
CREATE POLICY "custom_themes_tenant_read_assigned"
  ON public.custom_themes
  FOR SELECT
  USING (
    id IN (
      SELECT theme_id FROM public.custom_theme_tenants
      WHERE tenant_id IN (
        SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()
      )
    )
  );

-- الأدمن كامل الصلاحيات
CREATE POLICY "custom_themes_admin_all"
  ON public.custom_themes
  FOR ALL
  USING (public.is_admin())
  WITH CHECK (public.is_admin());
```

### سياسات `custom_theme_tenants`
```sql
-- المكاتب تقرأ تعيينات قوالبها
CREATE POLICY "custom_theme_tenants_tenant_read_own"
  ON public.custom_theme_tenants
  FOR SELECT
  USING (
    tenant_id IN (
      SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()
    )
  );

-- الأدمن كامل الصلاحيات
CREATE POLICY "custom_theme_tenants_admin_all"
  ON public.custom_theme_tenants
  FOR ALL
  USING (public.is_admin())
  WITH CHECK (public.is_admin());
```

### سياسات `visitor_events`
```sql
-- أي أحد يستطيع إدراج حدث زيارة (يُسجَّل من middleware)
CREATE POLICY "visitor_events_anyone_insert"
  ON public.visitor_events
  FOR INSERT
  WITH CHECK (true);

-- المكتب يقرأ أحداث زوار موقعه فقط
CREATE POLICY "visitor_events_tenant_read_own"
  ON public.visitor_events
  FOR SELECT
  USING (
    tenant_id IN (
      SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()
    )
  );

-- الأدمن يقرأ كل الأحداث
CREATE POLICY "visitor_events_admin_read_all"
  ON public.visitor_events
  FOR SELECT
  USING (public.is_admin());
```

---

## 10. سكريبت بذر البيانات التجريبية الكامل

شغّل هذا السكريبت كاملاً في Supabase SQL Editor لتعبئة قاعدة البيانات ببيانات تجريبية حقيقية:

```sql
-- ========================================================
-- SEED: وجود — بيانات تجريبية كاملة
-- شغّل مرة واحدة بعد إنشاء السكيما والسياسات
-- ========================================================

BEGIN;

-- --------------------------------------------------------
-- 1. تعطيل RLS مؤقتاً للبذر عبر service role (اختياري)
-- --------------------------------------------------------
-- إذا كنت تشغّل هذا عبر service role، لا حاجة لتعطيل RLS.
-- RLS تُحترم تلقائياً مع service role (تجاوز كامل).

-- --------------------------------------------------------
-- 2. إنشاء المكاتب الـ 12
-- --------------------------------------------------------

INSERT INTO public.tenants (id, slug, name_ar, name_en, sector, plan, is_active, starts_at, ends_at, phone, whatsapp, email, address_ar, social, current_template, created_at)
VALUES
  ('a1fab100-0001-0000-0000-000000000001', 'alfarabi',    'مكتب الفارابي للاستشارات الهندسية',   'Al-Farabi Engineering Consultants', 'architecture', 'premium', true, '2025-09-01', '2026-09-01', '+966501234567', '+966501234567', 'info@alfarabi-eng.sa',  'الرياض، حي الورود، طريق الملك فهد', '{"instagram":"alfarabi.eng","twitter":"alfarabi_eng","linkedin":"alfarabi-engineering","snapchat":"","tiktok":""}', 'modern',   '2024-09-01'),
  ('a1fab100-0002-0000-0000-000000000002', 'darbinaa',    'شركة دار البناء للمقاولات',            'Dar Al-Binaa Construction',         'contractor',   'pro',     true, '2024-12-15', '2025-12-15', '+966502345678', '+966502345678', 'info@darbinaa.sa',      'جدة، حي السلامة',                   '{"instagram":"darbinaa","twitter":"","linkedin":"","snapchat":"","tiktok":""}',                                      'classic',  '2024-12-15'),
  ('a1fab100-0003-0000-0000-000000000003', 'alabraj',     'مجموعة الأبراج للتطوير العقاري',       'Al-Abraj Real Estate Group',        'realestate',   'premium', true, '2025-03-20', '2026-03-20', '+966503456789', '+966503456789', 'info@alabraj.sa',       'الرياض، طريق العليا',               '{"instagram":"alabraj.sa","twitter":"alabraj_re","linkedin":"","snapchat":"","tiktok":""}',                          'luxury',   '2025-03-20'),
  ('a1fab100-0004-0000-0000-000000000004', 'nawa-studio', 'استوديو نوى للديكور الداخلي',          'Nawa Interior Design Studio',       'interior',     'pro',     true, '2024-08-10', '2025-08-10', '+966504567890', '+966504567890', 'hello@nawa-studio.sa',  'الرياض، حي المرسلات',               '{"instagram":"nawa.studio","twitter":"","linkedin":"","snapchat":"nawastudio","tiktok":"nawastudio"}',              'minimal',  '2024-08-10'),
  ('a1fab100-0005-0000-0000-000000000005', 'fahad-photo', 'فهد الشهري للتصوير',                  'Fahad Al-Shahri Photography',       'photo',        'basic',   true, '2024-07-05', '2025-07-05', '+966505678901', '+966505678901', 'fahad@photo.sa',        'الدمام، حي الفيصلية',               '{"instagram":"fahad.photo","twitter":"","linkedin":"","snapchat":"fahad_captures","tiktok":"fahad_photo"}',         'studio',   '2024-07-05'),
  ('a1fab100-0006-0000-0000-000000000006', 'zahrani-law', 'مكتب الزهراني للمحاماة',              'Al-Zahrani Law Firm',               'legal',        'pro',     false,'2024-06-01', '2025-06-01', '+966506789012', '+966506789012', 'info@zahrani-law.sa',   'الرياض، مركز الملك عبدالعزيز',      '{"instagram":"","twitter":"zahrani_law","linkedin":"zahrani-law","snapchat":"","tiktok":""}',                        'classic',  '2024-06-01'),
  ('a1fab100-0007-0000-0000-000000000007', 'elite-clinic','عيادات النخبة الطبية',                'Elite Medical Clinics',             'medical',      'premium', true, '2025-01-30', '2026-01-30', '+966507890123', '+966507890123', 'info@elite-clinic.sa',  'الرياض، حي العليا',                 '{"instagram":"elite.clinics","twitter":"","linkedin":"elite-clinics","snapchat":"","tiktok":""}',                    'minimal',  '2025-01-30'),
  ('a1fab100-0008-0000-0000-000000000008', 'rowad-eng',   'مكتب الرواد الهندسي',                 'Al-Rowad Engineering',              'architecture', 'basic',   true, '2024-06-15', '2025-06-15', '+966508901234', '+966508901234', 'info@rowad-eng.sa',     'جدة، حي النزهة',                    '{"instagram":"rowad.eng","twitter":"","linkedin":"","snapchat":"","tiktok":""}',                                     'heritage', '2024-06-15'),
  ('a1fab100-0009-0000-0000-000000000009', 'golden-arch', 'شركة المعمار الذهبي',                 'Golden Architecture Co.',           'architecture', 'pro',     true, '2025-04-22', '2026-04-22', '+966509012345', '+966509012345', 'info@golden-arch.sa',   'الرياض، طريق التخصصي',              '{"instagram":"golden_arch","twitter":"golden_arch","linkedin":"","snapchat":"","tiktok":""}',                        'modern',   '2025-04-22'),
  ('a1fab100-000a-0000-0000-000000000010', 'khat-studio', 'استوديو خط للديكور',                  'Khat Interior Studio',              'interior',     'basic',   true, '2025-02-18', '2026-02-18', '+966510123456', '+966510123456', 'hello@khat-studio.sa',  'جدة، حي الروضة',                    '{"instagram":"khat.studio","twitter":"","linkedin":"","snapchat":"khat_studio","tiktok":""}',                       'studio',   '2025-02-18'),
  ('a1fab100-000b-0000-0000-000000000011', 'house-group', 'مجموعة البيت المعماري',               'House Architecture Group',          'architecture', 'pro',     true, '2024-06-04', '2026-06-04', '+966511234567', '+966511234567', 'info@house-group.sa',   'الرياض، حي الملز',                  '{"instagram":"house.arch","twitter":"","linkedin":"house-arch-group","snapchat":"","tiktok":""}',                    'classic',  '2024-06-04'),
  ('a1fab100-000c-0000-0000-000000000012', 'qimah',       'مكاتب القمة الاستشارية',              'Qimah Consulting',                  'general',      'basic',   false,'2024-05-20', '2025-05-20', '+966512345678', '+966512345678', 'info@qimah.sa',         'الدمام، حي الشاطئ',                 '{"instagram":"","twitter":"","linkedin":"qimah-consulting","snapchat":"","tiktok":""}',                              'modern',   '2024-05-20')
ON CONFLICT (slug) DO NOTHING;

-- تحديث بيانات الفارابي الكاملة (المكتب التجريبي الرئيسي)
UPDATE public.tenants SET
  about_ar       = 'مكتب الفارابي للاستشارات الهندسية مكتب سعودي متخصص في التصميم المعماري والإشراف الإنشائي، تأسس عام 1432هـ ويضم نخبة من المهندسين والمعماريين. نقدم خدماتنا للقطاعين العام والخاص بمعايير دولية وحسّ محلي عميق، ونؤمن أن المعمار الجيد يبدأ من فهم المكان والناس قبل الخط الأول على الورق.',
  about_en       = 'Al-Farabi is a Saudi architecture and engineering consultancy founded in 2011, specializing in architectural design and construction supervision across public and private sectors.',
  custom_domain  = 'alfarabi-eng.com',
  maps_url       = 'https://maps.google.com/?q=24.7136,46.6753',
  whatsapp_note  = 'يسعدنا تلقي استفساراتكم'
WHERE slug = 'alfarabi';

-- --------------------------------------------------------
-- 3. مشاريع مكتب الفارابي (8 مشاريع)
-- --------------------------------------------------------

INSERT INTO public.projects (id, tenant_id, title_ar, title_en, description_ar, category, location, year, is_featured, status, area_sqm, rooms, bathrooms, display_order, tags)
VALUES
  ('b0000001-0000-0000-0000-000000000001', 'a1fab100-0001-0000-0000-000000000001',
   'مجمع الواحة السكني', 'Al-Waha Residential Compound',
   'مجمع سكني متكامل يضم 45 وحدة سكنية متنوعة، صُمِّم بأسلوب معماري عصري يمزج بين الخصوصية العائلية ومتطلبات الحياة الحديثة. يشتمل المجمع على مناطق ترفيهية وحدائق داخلية ومواقف خاصة.',
   'سكني', 'الرياض - حي الياسمين', 2024, true, 'مكتمل', 18500, null, null, 1,
   ARRAY['سكني','فلل','مجمع']),
  ('b0000001-0000-0000-0000-000000000002', 'a1fab100-0001-0000-0000-000000000001',
   'برج النخيل التجاري', 'Al-Nakheel Commercial Tower',
   'برج تجاري من 22 طابقاً في قلب المنطقة المالية بالرياض. يتضمن مساحات مكتبية مرنة، طابق تجاري في الأرضية، ومنصة مشاهدة في الطابق الأعلى. يُعدّ من أكثر المشاريع الطموحة في محفظة المكتب.',
   'تجاري', 'الرياض - المركز المالي', 2024, true, 'تحت الإنشاء', 42000, null, null, 2,
   ARRAY['تجاري','برج','مكاتب']),
  ('b0000001-0000-0000-0000-000000000003', 'a1fab100-0001-0000-0000-000000000001',
   'مدرسة الرواد الأهلية', 'Al-Rowad Private School',
   'مبنى مدرسي متكامل بطاقة 1200 طالب، صُمِّم وفق أحدث معايير البيئات التعليمية. يشتمل على قاعات متعددة الأغراض، مختبرات علمية، وملاعب مفتوحة ومغطاة.',
   'تعليمي', 'جدة - حي الزهراء', 2023, true, 'مكتمل', 12000, null, null, 3,
   ARRAY['تعليمي','مدرسة']),
  ('b0000001-0000-0000-0000-000000000004', 'a1fab100-0001-0000-0000-000000000001',
   'فيلا الورود الخاصة', 'Al-Wurood Private Villa',
   'فيلا خاصة فاخرة تجمع بين الطراز الكلاسيكي والنفَس المعاصر. تتوزع على 3 طوابق بمساحة 850 م²، وتشتمل على مجلس خارجي، حوض سباحة، وحديقة خاصة محاطة بسور زجاجي.',
   'سكني', 'الرياض - حي الورود', 2024, true, 'مكتمل', 850, 6, 7, 4,
   ARRAY['فيلا','سكني','فاخر']),
  ('b0000001-0000-0000-0000-000000000005', 'a1fab100-0001-0000-0000-000000000001',
   'مستشفى الأمير سلطان', 'Prince Sultan Hospital Extension',
   'توسعة للمبنى الرئيسي لمستشفى الأمير سلطان بالدمام بمساحة 28,000 م²، تضم أجنحة استشفاء جديدة ومركز للطوارئ ومواقف متعددة الطوابق.',
   'صحي', 'الدمام', 2023, false, 'مكتمل', 28000, null, null, 5,
   ARRAY['صحي','مستشفى','توسعة']),
  ('b0000001-0000-0000-0000-000000000006', 'a1fab100-0001-0000-0000-000000000001',
   'مجمع الياسمين التجاري', 'Yasmin Commercial Plaza',
   'مجمع تجاري بطابقين على مساحة 9,500 م² بالرياض، يضم 64 محلاً تجارياً ومطاعم ومنطقة جلوس خارجية. صُمِّم بواجهات زجاجية تعكس الضوء الطبيعي.',
   'تجاري', 'الرياض', 2023, false, 'مكتمل', 9500, null, null, 6,
   ARRAY['تجاري','مجمع']),
  ('b0000001-0000-0000-0000-000000000007', 'a1fab100-0001-0000-0000-000000000001',
   'مسجد الفرقان', 'Al-Furqan Mosque',
   'مسجد جامع بطاقة 1,800 مصلٍّ، يجمع بين العمارة الإسلامية الأصيلة واشتراطات الكود السعودي الحديث. يتميز بمنارتين وقبة مركزية وتهوية طبيعية متقدمة.',
   'ديني', 'الرياض', 2022, false, 'مكتمل', 2100, null, null, 7,
   ARRAY['ديني','مسجد']),
  ('b0000001-0000-0000-0000-000000000008', 'a1fab100-0001-0000-0000-000000000001',
   'استراحة الصحراء', 'Desert Retreat',
   'استراحة سياحية فاخرة في العلا، مستوحاة من العمارة الصخرية المحلية. تتضمن 4 غرف نوم، مجلس مفتوح يطل على الجبال، وحمام سباحة لانهائي.',
   'سكني', 'العلا', 2024, false, 'مكتمل', 1800, 4, 4, 8,
   ARRAY['سكني','استراحة','سياحي'])
ON CONFLICT (id) DO NOTHING;

-- --------------------------------------------------------
-- 4. الخدمات والمميزات (content_blocks) — الفارابي
-- --------------------------------------------------------

INSERT INTO public.content_blocks (tenant_id, type, title, description, icon, display_order, is_published)
VALUES
  -- الخدمات
  ('a1fab100-0001-0000-0000-000000000001', 'service', 'التصميم المعماري',
   'حلول تصميمية متكاملة من المخطط الأولي إلى المخططات التنفيذية الكاملة بما فيها ملفات BIM',
   'cube', 1, true),
  ('a1fab100-0001-0000-0000-000000000001', 'service', 'الإشراف الإنشائي',
   'إشراف ميداني دقيق على كل مراحل التنفيذ مع تقارير أسبوعية وصور ميدانية لصاحب المشروع',
   'shield', 2, true),
  ('a1fab100-0001-0000-0000-000000000001', 'service', 'دراسات الجدوى',
   'دراسات فنية واقتصادية مفصّلة قبل بدء أي مشروع لضمان القرار الصحيح',
   'bar', 3, true),
  ('a1fab100-0001-0000-0000-000000000001', 'service', 'التصميم الداخلي',
   'تنسيق داخلي ينسجم مع الهوية المعمارية للمشروع من اختيار المواد إلى التشطيبات النهائية',
   'palette', 4, true),
  -- المميزات
  ('a1fab100-0001-0000-0000-000000000001', 'feature', '14 سنة خبرة',
   'منذ 2011 ونحن نُسلّم بنفس الجودة والالتزام لكل عميل بصرف النظر عن حجم المشروع',
   'star', 1, true),
  ('a1fab100-0001-0000-0000-000000000001', 'feature', 'فريق سعودي بالكامل',
   'مهندسون ومعماريون متخرجون من الجامعات السعودية والدولية الرائدة',
   'users', 2, true),
  ('a1fab100-0001-0000-0000-000000000001', 'feature', 'كود البناء السعودي',
   'كل مشاريعنا متوافقة مع SBC بالكامل — لا اختصارات ولا مخاطر تنظيمية',
   'shield', 3, true),
  ('a1fab100-0001-0000-0000-000000000001', 'feature', 'تسليم في الموعد',
   '94% من مشاريعنا تُسلّم في الموعد المتفق عليه — نُدير الجدول الزمني بجدية تامة',
   'clock', 4, true);

-- --------------------------------------------------------
-- 5. إحصاءات الإنجاز — الفارابي
-- --------------------------------------------------------

INSERT INTO public.tenant_stats (tenant_id, value, prefix, suffix, label, display_order)
VALUES
  ('a1fab100-0001-0000-0000-000000000001', 14,  null, '+', 'سنة خبرة',      1),
  ('a1fab100-0001-0000-0000-000000000001', 220, null, '+', 'مشروع منجز',    2),
  ('a1fab100-0001-0000-0000-000000000001', 38,  null, null,'جائزة وتكريم',  3),
  ('a1fab100-0001-0000-0000-000000000001', 96,  null, '%', 'رضا العملاء',   4);

-- --------------------------------------------------------
-- 6. شهادات العملاء — الفارابي
-- --------------------------------------------------------

INSERT INTO public.tenant_testimonials (tenant_id, client_name, client_role, text, rating, display_order, is_published)
VALUES
  ('a1fab100-0001-0000-0000-000000000001',
   'م. عبدالله الراجحي', 'مدير عام، شركة الراجحي للاستثمار',
   'تعاملنا مع الفارابي على ثلاثة مشاريع كبرى. الجودة والالتزام بالمواعيد لم يخذلانا ولا مرة.',
   5, 1, true),
  ('a1fab100-0001-0000-0000-000000000001',
   'أ. منى السبيعي', 'مالكة فيلا خاصة',
   'تصميم فاق التوقعات. الفريق صبور جداً واستوعب كل تعديلاتي حتى وصلنا للنتيجة المثالية.',
   5, 2, true),
  ('a1fab100-0001-0000-0000-000000000001',
   'د. سعد القحطاني', 'رئيس مجلس إدارة، مدارس الرواد',
   'مشروع المدرسة كان معقداً ومليئاً بالاشتراطات. أنجزوه بمرونة عالية ودقة هندسية ممتازة.',
   5, 3, true);

-- --------------------------------------------------------
-- 7. الأسئلة الشائعة — الفارابي
-- --------------------------------------------------------

INSERT INTO public.tenant_faqs (tenant_id, question, answer, display_order, is_published)
VALUES
  ('a1fab100-0001-0000-0000-000000000001',
   'ما المناطق التي يخدمها مكتبكم؟',
   'نخدم جميع مناطق المملكة العربية السعودية، مع تركيز خاص على الرياض وجدة والدمام.',
   1, true),
  ('a1fab100-0001-0000-0000-000000000001',
   'كم تستغرق المرحلة التصميمية للفيلا؟',
   'عادةً ما بين 6 إلى 10 أسابيع للفيلا الخاصة، حسب درجة التخصيص ومدى تفاعل العميل في مراجعات التصميم.',
   2, true),
  ('a1fab100-0001-0000-0000-000000000001',
   'هل تشرفون على التنفيذ بعد التصميم؟',
   'نعم، نقدم خدمة الإشراف الإنشائي الكاملة كخدمة مستقلة أو مكملة لخدمة التصميم.',
   3, true),
  ('a1fab100-0001-0000-0000-000000000001',
   'كيف يتم احتساب الأتعاب؟',
   'نسبة من قيمة المشروع للتصميم، ورسوم شهرية ثابتة للإشراف. نرسل عرضاً تفصيلياً بعد الاجتماع الأول.',
   4, true);

-- --------------------------------------------------------
-- 8. سجلات الاشتراكات
-- --------------------------------------------------------

-- الفارابي
INSERT INTO public.subscription_logs (tenant_id, action, plan, amount, notes, performed_at)
VALUES
  ('a1fab100-0001-0000-0000-000000000001', 'create',   'pro',     2000, 'تحويل #0011 — تفعيل أولي',              '2023-09-01'),
  ('a1fab100-0001-0000-0000-000000000001', 'upgrade',  'premium', 1500, 'فرق ترقية من Pro إلى Premium',          '2024-12-10'),
  ('a1fab100-0001-0000-0000-000000000001', 'renewal',  'premium', 3500, 'تحويل #4827 — تجديد سنوي عبر الراجحي', '2025-09-01'),

-- دار البناء
  ('a1fab100-0002-0000-0000-000000000002', 'create',  'pro',  2000, 'تحويل #0022', '2024-12-15'),

-- الأبراج
  ('a1fab100-0003-0000-0000-000000000003', 'create',  'premium', 3500, 'تحويل #0033', '2025-03-20'),

-- نوى ستوديو
  ('a1fab100-0004-0000-0000-000000000004', 'create',  'pro',  2000, 'تحويل #0044', '2024-08-10'),

-- الزهراني (موقوف)
  ('a1fab100-0006-0000-0000-000000000006', 'create',   'pro',  2000, 'تحويل #0066',            '2024-06-01'),
  ('a1fab100-0006-0000-0000-000000000006', 'suspend',  'pro',  null, 'إيقاف بعد انتهاء المدة', '2025-06-02'),

-- القمة (موقوف)
  ('a1fab100-000c-0000-0000-000000000012', 'create',   'basic', 1200, 'تحويل #0099',            '2024-05-20'),
  ('a1fab100-000c-0000-0000-000000000012', 'suspend',  'basic', null, 'إيقاف بعد انتهاء المدة', '2025-05-21');

COMMIT;
```

---

## 11. Supabase Storage — الإعداد الكامل

```sql
-- إنشاء bucket عام للمكاتب
INSERT INTO storage.buckets (id, name, public)
VALUES ('tenants', 'tenants', true)
ON CONFLICT (id) DO NOTHING;

-- سياسة القراءة العامة
CREATE POLICY "tenants_storage_public_read"
  ON storage.objects
  FOR SELECT
  USING (bucket_id = 'tenants');

-- سياسة الكتابة: صاحب المكتب يكتب في مجلده فقط
-- المسار: {tenant_id}/...
CREATE POLICY "tenants_storage_tenant_write"
  ON storage.objects
  FOR INSERT
  WITH CHECK (
    bucket_id = 'tenants'
    AND (storage.foldername(name))[1] IN (
      SELECT tenant_id::text FROM public.tenant_users WHERE user_id = auth.uid()
    )
  );

CREATE POLICY "tenants_storage_tenant_update"
  ON storage.objects
  FOR UPDATE
  USING (
    bucket_id = 'tenants'
    AND (storage.foldername(name))[1] IN (
      SELECT tenant_id::text FROM public.tenant_users WHERE user_id = auth.uid()
    )
  );

CREATE POLICY "tenants_storage_tenant_delete"
  ON storage.objects
  FOR DELETE
  USING (
    bucket_id = 'tenants'
    AND (storage.foldername(name))[1] IN (
      SELECT tenant_id::text FROM public.tenant_users WHERE user_id = auth.uid()
    )
  );

-- الأدمن: كامل الصلاحيات على Storage
CREATE POLICY "tenants_storage_admin_all"
  ON storage.objects
  FOR ALL
  USING (bucket_id = 'tenants' AND public.is_admin())
  WITH CHECK (bucket_id = 'tenants' AND public.is_admin());
```

**هيكل المجلدات:**
```
tenants/
  {tenant_id}/
    logo.webp
    cover.webp
    projects/
      {project_id}/
        cover.webp
        gallery/
          {image_id}.webp
```

**حدود الرفع (تُطبَّق في Server Action):**
| الملف | الحد | الصيغ المقبولة |
|---|---|---|
| الشعار | 2 MB | PNG, JPG, SVG, WebP |
| صورة الغلاف | 5 MB | JPG, WebP |
| صور المشاريع | 10 MB/صورة، 20 صورة/مشروع | JPG, WebP |
| التخزين الكلي | Basic: 500MB · Pro: 2GB · Premium: 10GB | — |

---

## 12. الباقات وحدودها

```typescript
export const PLANS = {
  basic: {
    id: 'basic',
    label: 'Basic',
    labelAr: 'أساسية',
    priceYearly: 1200,
    projects: 10,
    storage_mb: 500,
    templates: ['modern'],
    customDomain: false,
    description: 'مناسبة للمكاتب الناشئة',
  },
  pro: {
    id: 'pro',
    label: 'Pro',
    labelAr: 'احترافية',
    priceYearly: 2000,
    projects: 30,
    storage_mb: 2000,
    templates: ['modern', 'classic', 'heritage', 'minimal', 'luxury', 'studio'],
    customDomain: false,
    description: 'للمكاتب المتوسطة والمتنامية',
  },
  premium: {
    id: 'premium',
    label: 'Premium',
    labelAr: 'بريميوم',
    priceYearly: 3500,
    projects: Infinity,
    storage_mb: 10000,
    templates: ['modern', 'classic', 'heritage', 'minimal', 'luxury', 'studio', 'custom'],
    customDomain: true,
    description: 'للمكاتب الكبيرة والعلامات التجارية',
  },
} as const;
```

**كل حد يُفرَض في 3 طبقات:**
1. UI: تعطيل الأزرار + رسالة توضيحية
2. Server Action: رفض العملية مع رسالة خطأ
3. RLS / DB: رفض نهائي من قاعدة البيانات

---

## 13. التوجيه متعدد المستأجرين (Middleware)

```typescript
// middleware.ts
import { createMiddlewareClient } from '@supabase/auth-helpers-nextjs';
import { NextRequest, NextResponse } from 'next/server';

const ROOT_DOMAIN = process.env.NEXT_PUBLIC_ROOT_DOMAIN!; // wujood.sa

export async function middleware(req: NextRequest) {
  const url   = req.nextUrl.clone();
  const host  = req.headers.get('host') || '';
  const path  = url.pathname;

  // 1. الدومين الجذر أو www — مرور مباشر
  if (host === ROOT_DOMAIN || host === `www.${ROOT_DOMAIN}` || host.includes('localhost')) {
    return handleRootDomain(req, url, path);
  }

  // 2. subdomain: {slug}.wujood.sa
  const subdomain = host.replace(`.${ROOT_DOMAIN}`, '');
  if (subdomain && subdomain !== host) {
    return handleTenantDomain(req, url, path, 'slug', subdomain);
  }

  // 3. دومين مخصص
  return handleTenantDomain(req, url, path, 'custom_domain', host);
}

async function handleRootDomain(req: NextRequest, url: URL, path: string) {
  // حماية /admin/*
  if (path.startsWith('/admin')) {
    const res  = NextResponse.next();
    const supabase = createMiddlewareClient({ req, res });
    const { data: { session } } = await supabase.auth.getSession();
    if (!session) {
      url.pathname = '/login';
      url.searchParams.set('redirect', path);
      return NextResponse.redirect(url);
    }
    const { data: admin } = await supabase
      .from('admin_users')
      .select('user_id')
      .eq('user_id', session.user.id)
      .single();
    if (!admin) {
      url.pathname = '/login';
      return NextResponse.redirect(url);
    }
  }
  // حماية /dashboard/*
  if (path.startsWith('/dashboard')) {
    const res  = NextResponse.next();
    const supabase = createMiddlewareClient({ req, res });
    const { data: { session } } = await supabase.auth.getSession();
    if (!session) {
      url.pathname = '/login';
      url.searchParams.set('redirect', path);
      return NextResponse.redirect(url);
    }
  }
  return NextResponse.next();
}

async function handleTenantDomain(
  req: NextRequest,
  url: URL,
  path: string,
  lookupField: 'slug' | 'custom_domain',
  lookupValue: string,
) {
  const res = NextResponse.next();
  const supabase = createMiddlewareClient({ req, res });

  const { data: tenant } = await supabase
    .from('tenants')
    .select('id, slug, is_active, ends_at')
    .eq(lookupField, lookupValue)
    .single();

  if (!tenant) {
    url.pathname = '/404';
    return NextResponse.rewrite(url);
  }

  if (!tenant.is_active) {
    url.pathname = '/404';
    return NextResponse.rewrite(url);
  }

  if (new Date(tenant.ends_at) < new Date()) {
    url.pathname = '/expired';
    return NextResponse.rewrite(url);
  }

  // إعادة الكتابة لمجلد _site
  const rewrite = NextResponse.rewrite(
    new URL(`/_site/${tenant.slug}${path}`, req.url)
  );
  rewrite.headers.set('x-tenant-id',   tenant.id);
  rewrite.headers.set('x-tenant-slug', tenant.slug);
  return rewrite;
}

export const config = {
  matcher: ['/((?!_next/static|_next/image|favicon.ico).*)'],
};
```

---

## 14. كل صفحات المنصة — مع المتطلبات الخلفية الكاملة

### A. الصفحات العامة (root domain)
| الراوت | الوصف | Backend |
|---|---|---|
| `/` | Landing تسويقية للمنصة | Static — لا يحتاج DB |
| `/login` | تسجيل دخول (مكتب + أدمن) | `supabase.auth.signInWithPassword` |
| `/expired` | صفحة "انتهى الاشتراك" | يُحوَّل من middleware |
| `/404` | صفحة غير موجود | Static |

### B. داشبورد المكتب (محمي بـ tenant_users)
| الراوت | الوصف | البيانات المطلوبة |
|---|---|---|
| `/dashboard` | الرئيسية: إحصاءات سريعة + خطوات تالية + حالة الاشتراك | `tenants` + `projects.count` + `visitor_events.count` |
| `/dashboard/info` | المعلومات الأساسية: اسم، نبذة، شعار، غلاف، تواصل، سوشيال | `tenants` — UPDATE |
| `/dashboard/projects` | إدارة المشاريع: CRUD + رفع صور + DnD reorder | `projects` + `project_images` |
| `/dashboard/projects/[id]` | تعديل مشروع واحد + معرض الصور | `projects` + `project_images` |
| `/dashboard/services` | الخدمات والمميزات | `content_blocks` WHERE type IN ('service','feature') |
| `/dashboard/stats` | أرقام الإنجازات | `tenant_stats` |
| `/dashboard/testimonials` | شهادات العملاء | `tenant_testimonials` |
| `/dashboard/faqs` | الأسئلة الشائعة | `tenant_faqs` |
| `/dashboard/theme` | اختيار القالب + تخصيص الألوان | `tenants.current_template` + `tenants.theme_config` + `custom_themes` |
| `/dashboard/domain` | الـ subdomain + الدومين المخصص + CNAME | `tenants.slug` + `tenants.custom_domain` |
| `/dashboard/subscription` | حالة الاشتراك + السجل + تجديد عبر واتساب | `tenants.plan/starts_at/ends_at` + `subscription_logs` |
| `/dashboard/analytics` | تحليلات الزوار: مشاهدات، أجهزة، مصادر | `visitor_events` — GROUP BY |

### C. داشبورد الأدمن (محمي بـ admin_users)
| الراوت | الوصف | البيانات المطلوبة |
|---|---|---|
| `/admin` | إحصائيات المنصة + تنبيهات | `tenants` counts + `subscription_logs` totals |
| `/admin/tenants` | جدول كل المكاتب + بحث + فلترة + pagination | `tenants` JOIN `tenant_users` |
| `/admin/tenants/new` | إنشاء مكتب جديد | Server Action: `auth.admin.createUser` + INSERT `tenants` + `tenant_users` + `subscription_logs` + Resend email |
| `/admin/tenants/[id]` | تفاصيل المكتب + إجراءات الاشتراك | `tenants` + `subscription_logs` + `projects.count` |
| `/admin/templates` | إدارة القوالب المخصصة | `custom_themes` |
| `/admin/templates/builder/[id?]` | محرر القوالب المرئي | `custom_themes.config` JSONB |
| `/admin/stats` | إحصاءات شاملة للمنصة | `tenants` + `visitor_events` + `subscription_logs` |
| `/admin/logs` | سجل كل العمليات | `subscription_logs` ORDER BY performed_at DESC |
| `/admin/settings` | إعدادات المنصة + قوالب الإيميل | env vars + DB config |

### D. موقع المكتب العام (يُعرض من `/_site/[slug]/`)
| الراوت | الوصف | البيانات المطلوبة |
|---|---|---|
| `/` (الرئيسية) | hero + about + services + projects (featured) + stats + testimonials + faqs + cta + footer | كل جداول المكتب |
| `/projects` | كل المشاريع + فلتر بالتصنيف | `projects` WHERE tenant_id + deleted_at IS NULL |
| `/projects/[id]` | تفاصيل مشروع واحد + lightbox الصور | `projects` + `project_images` |
| `/contact` | صفحة التواصل: رقم، إيميل، واتساب، خريطة | `tenants.phone/whatsapp/email/maps_url` |

---

## 15. الإيميلات التلقائية — Resend

| المناسبة | المستلم | المحتوى | طريقة التشغيل |
|---|---|---|---|
| إنشاء حساب جديد | المكتب | ترحيب + بيانات الدخول + رابط الداشبورد | Server Action عند إنشاء tenant |
| تفعيل الحساب | المكتب | إشعار التفعيل + رابط الموقع | Server Action |
| تجديد الاشتراك | المكتب | تأكيد التجديد + تاريخ الانتهاء الجديد | Server Action |
| إيقاف الحساب | المكتب | إشعار الإيقاف + تعليمات التجديد + رابط واتساب | Server Action |
| 30 يوم قبل الانتهاء | المكتب | تذكير بالتجديد + رابط واتساب الدعم | **Vercel Cron يومي** يفحص ends_at |
| 7 أيام قبل الانتهاء | المكتب | تذكير عاجل + سعر التجديد | **Vercel Cron يومي** |

```typescript
// مثال على قالب إيميل الترحيب (Resend + React Email)
import { Html, Body, Heading, Text, Button, Section, Hr } from '@react-email/components';

export function WelcomeEmail({ tenantName, loginEmail, loginPassword, dashboardUrl, siteUrl }: {
  tenantName: string;
  loginEmail: string;
  loginPassword: string;
  dashboardUrl: string;
  siteUrl: string;
}) {
  return (
    <Html dir="rtl" lang="ar">
      <Body style={{ fontFamily: 'Tajawal, Arial, sans-serif', background: '#faf8f3', padding: '40px 20px' }}>
        <Section style={{ maxWidth: '560px', margin: '0 auto', background: '#fff', borderRadius: '12px', padding: '40px' }}>
          <Heading style={{ color: '#0e3b2e', fontSize: '24px' }}>أهلاً بك في وجود 👋</Heading>
          <Text>تم إنشاء موقعك على منصة <strong>وجود</strong> بنجاح يا {tenantName}.</Text>
          <Hr />
          <Text>بيانات دخولك للداشبورد:</Text>
          <Text><strong>الإيميل:</strong> {loginEmail}</Text>
          <Text><strong>كلمة المرور:</strong> {loginPassword}</Text>
          <Button href={dashboardUrl} style={{ background: '#0e3b2e', color: '#fff', padding: '12px 24px', borderRadius: '8px' }}>
            افتح الداشبورد
          </Button>
          <Hr />
          <Text>رابط موقعك: <a href={siteUrl}>{siteUrl}</a></Text>
          <Text style={{ fontSize: '12px', color: '#888' }}>فريق وجود — للتواصل عبر واتساب</Text>
        </Section>
      </Body>
    </Html>
  );
}
```

---

## 16. محرك القوالب الديناميكي

```typescript
// نوع بيانات إعدادات القالب (theme_config JSONB)
export type ThemeConfig = {
  primary:    string;   // '#0e3b2e'
  accent:     string;   // '#b08a3e'
  bg:         string;   // '#faf8f3'
  text:       string;   // '#14201a'
  radius:     number;   // 8 (px)
  fontHead:   string;   // 'Reem Kufi'
  fontBody:   string;   // 'IBM Plex Sans Arabic'
  heroStyle:  string;   // 'fullscreen' | 'split' | 'split-reverse' | 'centered' | 'minimal' | 'cinematic'
  dark:       boolean;  // false
};

// استخدامه في القوالب
// كل قالب يبدأ بـ:
const cssVars = {
  '--p-primary': config.primary,
  '--p-accent':  config.accent,
  '--p-bg':      config.bg,
  '--p-text':    config.text,
  '--p-r':       `${config.radius}px`,
  '--p-fhead':   `'${config.fontHead}', sans-serif`,
  '--p-fbody':   `'${config.fontBody}', sans-serif`,
};

// <div style={cssVars as React.CSSProperties}>
```

---

## 17. القطاعات المهنية المدعومة

```typescript
export const SECTORS = {
  architecture: {
    label:       'هندسة معمارية وإنشائية',
    projectWord: 'مشاريع',
    actionLabel: 'استعرض مشاريعنا',
    icon:        'building',
  },
  contractor: {
    label:       'مقاولات بناء',
    projectWord: 'مشاريع منجزة',
    actionLabel: 'أعمالنا',
    icon:        'hammer',
  },
  realestate: {
    label:       'تطوير عقاري',
    projectWord: 'وحدات سكنية',
    actionLabel: 'استعرض الوحدات',
    icon:        'home',
  },
  interior: {
    label:       'ديكور داخلي',
    projectWord: 'أعمال',
    actionLabel: 'استعرض الأعمال',
    icon:        'palette',
  },
  photo: {
    label:       'تصوير',
    projectWord: 'بورتفوليو',
    actionLabel: 'استعرض الأعمال',
    icon:        'camera',
  },
  legal: {
    label:       'استشارات قانونية',
    projectWord: 'خدمات',
    actionLabel: 'خدماتنا',
    icon:        'scale',
  },
  medical: {
    label:       'عيادات طبية',
    projectWord: 'تخصصات',
    actionLabel: 'خدماتنا',
    icon:        'heart',
  },
  general: {
    label:       'مكتب عام',
    projectWord: 'أعمال',
    actionLabel: 'أعمالنا',
    icon:        'briefcase',
  },
} as const;
```

---

## 18. حالات الحساب

| الحالة | `is_active` | `ends_at` | ما يراه الزائر | ما يراه المكتب في الداشبورد |
|---|---|---|---|---|
| نشط ومدفوع | `true` | المستقبل | الموقع الكامل | كل شيء يعمل |
| انتهى الاشتراك | `true` | الماضي | صفحة "انتهى الاشتراك — تواصل مع المكتب" | تحذير + تعليمات التجديد |
| موقوف يدوياً | `false` | أي قيمة | 404 | رسالة إيقاف + تعليمات |

---

## 19. ترتيب البناء (الأولوية — اتبعه حرفياً)

### المرحلة 1 — البنية التحتية
1. أنشئ مشروع Next.js 14 بـ `npx create-next-app@latest wujood --typescript --tailwind --app --src-dir`
2. مشروع Supabase **جاهز ومُنشأ**: `yikgyugotreprbtaimzm`
3. افتح **Supabase SQL Editor** → الصق محتوى ملف `migration.sql` كاملاً → اضغط Run
   - ينشئ 13 جدول + indexes + functions + triggers
   - يفعّل RLS على كل الجداول مع 40+ policy
   - ينشئ bucket `tenants` مع سياسات Storage
   - يُسجّل حساب الأدمن في `admin_users`
   - يُدخل 12 مكتب تجريبي + 8 مشاريع + خدمات + شهادات + إحصاءات
4. تحقق: الـ Query الأخيرة في migration.sql تعرض عدد السجلات في كل جدول

### المرحلة 2 — Middleware والتوجيه
1. اكتب `middleware.ts` (القسم 13)
2. اختبر محلياً: `127.0.0.1` → الـ root domain، `test.localhost:3000` → tenant
3. أضف صفحة `/expired`
4. أضف صفحة `/404`

### المرحلة 3 — المصادقة
1. صفحة `/login` + Supabase Auth wiring (مرجع: `src/views/auth.jsx`)
2. إعداد `@supabase/auth-helpers-nextjs`
3. Protected routes في `middleware.ts`

### المرحلة 4 — داشبورد المكتب (الأهم)
1. Shell + sidebar (مرجع: `src/views/tenant.jsx` → `TenantShell`)
2. `/dashboard` الرئيسية
3. `/dashboard/info` + رفع الشعار/الغلاف لـ Storage
4. `/dashboard/projects` — CRUD + DnD reorder + رفع متعدد للصور
5. `/dashboard/projects/[id]` — تعديل مشروع + معرض
6. `/dashboard/services` — content_blocks
7. `/dashboard/stats` — tenant_stats
8. `/dashboard/testimonials` — tenant_testimonials
9. `/dashboard/faqs` — tenant_faqs
10. `/dashboard/theme` — اختيار القالب
11. `/dashboard/domain` — subdomain + custom domain
12. `/dashboard/subscription` — حالة + سجل + واتساب
13. `/dashboard/analytics` — visitor_events

### المرحلة 5 — موقع المكتب العام
1. `/_site/[slug]/page.tsx` — يحمّل القالب حسب `current_template`
2. قالب Modern أولاً (مرجع: `src/views/publicSite.jsx`)
3. ثم: Classic, Heritage, Minimal, Luxury, Studio
4. `/projects` + `/projects/[id]` + `/contact`
5. زر واتساب العائم

### المرحلة 6 — داشبورد الأدمن
1. Shell (مرجع: `src/views/admin.jsx`)
2. `/admin` — الإحصاءات
3. `/admin/tenants` — الجدول + بحث
4. `/admin/tenants/new` — Server Action كامل
5. `/admin/tenants/[id]` — إجراءات الاشتراك
6. `/admin/templates` + Builder
7. `/admin/stats` + `/admin/logs` + `/admin/settings`

### المرحلة 7 — الإيميلات
1. قوالب Resend (6 قوالب — القسم 15)
2. ربطها بالـ Server Actions
3. Vercel Cron لتذكيرات انتهاء الاشتراك

### المرحلة 8 — التحليلات
1. Tracking endpoint من middleware
2. لوحة تحليلات المكتب
3. لوحة تحليلات الأدمن

### المرحلة 9 — محرر القوالب
1. CRUD للقوالب في `/admin/templates`
2. المحرر المرئي (مرجع: `src/views/themeBuilder.jsx`)
3. ربط القوالب بالمكاتب

### المرحلة 10 — النشر
1. Vercel + Wildcard Domain `*.wujood.sa`
2. ضبط Custom Domains
3. اختبار end-to-end

---

## 20. معايير القبول الكاملة

### وظيفياً
- [ ] أدمن `ziyadadmin@wujood.com` يدخل إلى `/admin` بدون أي مشكلة
- [ ] أدمن يُنشئ مكتب جديد → إيميل ترحيب يصل خلال دقائق
- [ ] صاحب المكتب يدخل → يرى داشبورده فقط ولا يستطيع رؤية بيانات مكتب آخر
- [ ] صاحب المكتب يحاول رفع مشروع 11 في Basic → يُمنع مع رسالة واضحة
- [ ] صاحب المكتب يحاول رفع صورة 15MB → يُمنع
- [ ] `alfarabi.wujood.sa` يفتح موقع مكتب الفارابي
- [ ] `alfarabi-eng.com` (بعد CNAME) يفتح نفس الموقع
- [ ] انتهاء `ends_at` → الزائر يرى صفحة "انتهى الاشتراك"
- [ ] `is_active = false` → الزائر يرى 404
- [ ] تغيير القالب من الداشبورد يظهر فوراً على الموقع العام

### أمنياً
- [ ] محاولة API call مباشرة لبيانات مكتب آخر تُرفض بـ 403 (RLS)
- [ ] غير الأدمن يحاول `/admin/*` → redirect للـ login
- [ ] `SUPABASE_SERVICE_ROLE_KEY` ليس في أي client bundle
- [ ] كل الإدخالات validated بـ Zod في الـ Server Actions
- [ ] تغيير الـ slug يُرفض برسالة خطأ واضحة

### أداءً
- [ ] LCP < 1.5s على Slow 3G لموقع المكتب
- [ ] صور WebP مع `next/image` وـ `sizes` صحيح
- [ ] داشبورد يفتح في أقل من 2s

### تجربة المستخدم
- [ ] كل النصوص عربية + RTL بدون مشاكل (dir="rtl" على html)
- [ ] Toast notifications عند الحفظ والأخطاء
- [ ] Loading states في كل operation (Suspense + skeleton)
- [ ] Empty states واضحة في كل قائمة
- [ ] Confirmation modal للحذف
- [ ] Mobile dashboard: قائمة سفلية بدلاً من sidebar

---

## 21. البيانات الحقيقية من Supabase (المشروع الحالي)

### Project Reference
```
Project Ref : yikgyugotreprbtaimzm
URL         : https://yikgyugotreprbtaimzm.supabase.co
أُنشئ في   : 2026-05-27
```

### حساب الأدمن المُنشأ
```
user_id   : 7a01761f-13b6-4471-b4cd-35ffd5cb70fb
email     : ziyadadmin@wujood.com
password  : Wujood@Admin2026
أُنشئ في : 2026-05-27T16:30:51Z
```

> **الخطوة التالية:** شغّل `migration.sql` في Supabase SQL Editor — سيُنشئ كل الجداول ويُسجّل هذا الـ user_id في `admin_users` تلقائياً.

---

## 22. خارج النطاق (لا تبني إلا إذا طُلب صراحةً)

- نظام دفع إلكتروني (الدفع يدوي بالكامل)
- تطبيق جوال
- نموذج تواصل داخل موقع المكتب (العملاء يتواصلون خارجياً)
- API عام للمطورين
- تعدد اللغات للزوار (العربية حصراً الآن)

---

## 23. ملاحظات نهائية

- **استخدم الـ prototype مرجعاً بصرياً** — أعد كتابة الكود بـ TypeScript + Next.js
- **القوالب** (`src/views/templates/`) جاهزة تقريباً — Tailwind المجرد، انقلها بأقل تعديل
- **الداشبوردات** أعد بناءها على shadcn — نفس التصميم بـ components مختلفة
- استخدم **Supabase JS client** مباشرة (لا Drizzle) — أبسط مع RLS
- اكتب اختبارات RLS باستخدام `SET ROLE` في Postgres

> **عند الانتهاء:** لقطات شاشة لكل صفحة، تقرير اختبارات RLS، نسخة احتياطية `pg_dump` من Supabase.

— نهاية الـ Brief
