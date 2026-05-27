-- ============================================================
-- وجود (Wujood) — Migration v1
-- شغّل هذا الملف كاملاً في Supabase SQL Editor
-- المشروع: yikgyugotreprbtaimzm
-- التاريخ: 2026-05-27
-- ============================================================

BEGIN;

-- ============================================================
-- PART 1: TABLES
-- ============================================================

CREATE TABLE IF NOT EXISTS public.tenants (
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

CREATE TABLE IF NOT EXISTS public.tenant_users (
  id          UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id   UUID        NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
  user_id     UUID        NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  role        TEXT        NOT NULL DEFAULT 'owner',
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (tenant_id, user_id)
);

CREATE TABLE IF NOT EXISTS public.projects (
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

CREATE TABLE IF NOT EXISTS public.project_images (
  id            UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id    UUID        NOT NULL REFERENCES public.projects(id) ON DELETE CASCADE,
  tenant_id     UUID        NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
  url           TEXT        NOT NULL,
  display_order INT         NOT NULL DEFAULT 0,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.content_blocks (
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

CREATE TABLE IF NOT EXISTS public.tenant_stats (
  id            UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id     UUID        NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
  value         NUMERIC     NOT NULL,
  prefix        TEXT,
  suffix        TEXT,
  label         TEXT        NOT NULL,
  display_order INT         NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS public.tenant_testimonials (
  id            UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id     UUID        NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
  client_name   TEXT        NOT NULL,
  client_role   TEXT,
  text          TEXT        NOT NULL,
  rating        SMALLINT    CHECK (rating BETWEEN 1 AND 5),
  display_order INT         NOT NULL DEFAULT 0,
  is_published  BOOLEAN     NOT NULL DEFAULT true
);

CREATE TABLE IF NOT EXISTS public.tenant_faqs (
  id            UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id     UUID        NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
  question      TEXT        NOT NULL,
  answer        TEXT        NOT NULL,
  display_order INT         NOT NULL DEFAULT 0,
  is_published  BOOLEAN     NOT NULL DEFAULT true
);

CREATE TABLE IF NOT EXISTS public.subscription_logs (
  id           UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  tenant_id    UUID        NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
  action       TEXT        NOT NULL,
  plan         TEXT        NOT NULL,
  amount       NUMERIC,
  notes        TEXT,
  performed_by UUID        REFERENCES auth.users(id),
  performed_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.admin_users (
  user_id    UUID        PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.custom_themes (
  id            UUID        PRIMARY KEY DEFAULT gen_random_uuid(),
  name_ar       TEXT        NOT NULL,
  name_en       TEXT,
  description   TEXT,
  preview_url   TEXT,
  config        JSONB       NOT NULL DEFAULT '{}'::jsonb,
  required_plan TEXT        NOT NULL DEFAULT 'pro',
  visibility    TEXT        NOT NULL DEFAULT 'public',
  is_active     BOOLEAN     NOT NULL DEFAULT true,
  created_by    UUID        REFERENCES auth.users(id),
  created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.custom_theme_tenants (
  theme_id    UUID        NOT NULL REFERENCES public.custom_themes(id) ON DELETE CASCADE,
  tenant_id   UUID        NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
  assigned_by UUID        REFERENCES auth.users(id),
  assigned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  PRIMARY KEY (theme_id, tenant_id)
);

CREATE TABLE IF NOT EXISTS public.visitor_events (
  id              BIGSERIAL   PRIMARY KEY,
  tenant_id       UUID        NOT NULL REFERENCES public.tenants(id) ON DELETE CASCADE,
  path            TEXT        NOT NULL,
  referrer_host   TEXT,
  device_type     TEXT,
  country_code    TEXT,
  user_agent_hash TEXT,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ============================================================
-- PART 2: INDEXES
-- ============================================================

CREATE INDEX IF NOT EXISTS tenants_slug_idx            ON public.tenants (slug);
CREATE INDEX IF NOT EXISTS tenants_custom_domain_idx   ON public.tenants (custom_domain) WHERE custom_domain IS NOT NULL;
CREATE INDEX IF NOT EXISTS tenants_active_ends_idx     ON public.tenants (is_active, ends_at);
CREATE INDEX IF NOT EXISTS tenant_users_user_id_idx    ON public.tenant_users (user_id);
CREATE INDEX IF NOT EXISTS projects_tenant_deleted_idx ON public.projects (tenant_id, deleted_at);
CREATE INDEX IF NOT EXISTS projects_tenant_featured_idx ON public.projects (tenant_id, is_featured) WHERE deleted_at IS NULL;
CREATE INDEX IF NOT EXISTS project_images_project_order_idx ON public.project_images (project_id, display_order);
CREATE INDEX IF NOT EXISTS content_blocks_tenant_type_idx   ON public.content_blocks (tenant_id, type, is_published);
CREATE INDEX IF NOT EXISTS tenant_stats_order_idx      ON public.tenant_stats (tenant_id, display_order);
CREATE INDEX IF NOT EXISTS tenant_testimonials_idx     ON public.tenant_testimonials (tenant_id, is_published);
CREATE INDEX IF NOT EXISTS tenant_faqs_idx             ON public.tenant_faqs (tenant_id, is_published);
CREATE INDEX IF NOT EXISTS subscription_logs_idx       ON public.subscription_logs (tenant_id, performed_at DESC);
CREATE INDEX IF NOT EXISTS visitor_events_idx          ON public.visitor_events (tenant_id, created_at DESC);

-- ============================================================
-- PART 3: FUNCTIONS & TRIGGERS
-- ============================================================

CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.admin_users WHERE user_id = auth.uid()
  );
$$;

CREATE OR REPLACE FUNCTION public.prevent_slug_change()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  IF NEW.slug IS DISTINCT FROM OLD.slug THEN
    RAISE EXCEPTION 'لا يمكن تغيير slug بعد الإنشاء';
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS tenants_slug_immutable ON public.tenants;
CREATE TRIGGER tenants_slug_immutable
  BEFORE UPDATE ON public.tenants
  FOR EACH ROW
  EXECUTE FUNCTION public.prevent_slug_change();

CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS tenants_updated_at ON public.tenants;
CREATE TRIGGER tenants_updated_at
  BEFORE UPDATE ON public.tenants
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS projects_updated_at ON public.projects;
CREATE TRIGGER projects_updated_at
  BEFORE UPDATE ON public.projects
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- ============================================================
-- PART 4: ROW LEVEL SECURITY
-- ============================================================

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

-- --- tenants ---
DROP POLICY IF EXISTS "tenants_public_read_active"  ON public.tenants;
DROP POLICY IF EXISTS "tenants_tenant_read_own"     ON public.tenants;
DROP POLICY IF EXISTS "tenants_tenant_update_own"   ON public.tenants;
DROP POLICY IF EXISTS "tenants_admin_all"            ON public.tenants;

CREATE POLICY "tenants_public_read_active"
  ON public.tenants FOR SELECT
  USING (is_active = true AND ends_at > NOW());

CREATE POLICY "tenants_tenant_read_own"
  ON public.tenants FOR SELECT
  USING (id IN (SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()));

CREATE POLICY "tenants_tenant_update_own"
  ON public.tenants FOR UPDATE
  USING (id IN (SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()))
  WITH CHECK (id IN (SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()));

CREATE POLICY "tenants_admin_all"
  ON public.tenants FOR ALL
  USING (public.is_admin()) WITH CHECK (public.is_admin());

-- --- tenant_users ---
DROP POLICY IF EXISTS "tenant_users_tenant_read_own" ON public.tenant_users;
DROP POLICY IF EXISTS "tenant_users_admin_all"        ON public.tenant_users;

CREATE POLICY "tenant_users_tenant_read_own"
  ON public.tenant_users FOR SELECT
  USING (user_id = auth.uid());

CREATE POLICY "tenant_users_admin_all"
  ON public.tenant_users FOR ALL
  USING (public.is_admin()) WITH CHECK (public.is_admin());

-- --- projects ---
DROP POLICY IF EXISTS "projects_public_read"       ON public.projects;
DROP POLICY IF EXISTS "projects_tenant_crud_own"   ON public.projects;
DROP POLICY IF EXISTS "projects_admin_all"          ON public.projects;

CREATE POLICY "projects_public_read"
  ON public.projects FOR SELECT
  USING (
    deleted_at IS NULL
    AND tenant_id IN (SELECT id FROM public.tenants WHERE is_active = true AND ends_at > NOW())
  );

CREATE POLICY "projects_tenant_crud_own"
  ON public.projects FOR ALL
  USING (tenant_id IN (SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()))
  WITH CHECK (tenant_id IN (SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()));

CREATE POLICY "projects_admin_all"
  ON public.projects FOR ALL
  USING (public.is_admin()) WITH CHECK (public.is_admin());

-- --- project_images ---
DROP POLICY IF EXISTS "project_images_public_read"      ON public.project_images;
DROP POLICY IF EXISTS "project_images_tenant_crud_own"  ON public.project_images;
DROP POLICY IF EXISTS "project_images_admin_all"         ON public.project_images;

CREATE POLICY "project_images_public_read"
  ON public.project_images FOR SELECT
  USING (tenant_id IN (SELECT id FROM public.tenants WHERE is_active = true AND ends_at > NOW()));

CREATE POLICY "project_images_tenant_crud_own"
  ON public.project_images FOR ALL
  USING (tenant_id IN (SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()))
  WITH CHECK (tenant_id IN (SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()));

CREATE POLICY "project_images_admin_all"
  ON public.project_images FOR ALL
  USING (public.is_admin()) WITH CHECK (public.is_admin());

-- --- content_blocks ---
DROP POLICY IF EXISTS "content_blocks_public_read"      ON public.content_blocks;
DROP POLICY IF EXISTS "content_blocks_tenant_crud_own"  ON public.content_blocks;
DROP POLICY IF EXISTS "content_blocks_admin_all"         ON public.content_blocks;

CREATE POLICY "content_blocks_public_read"
  ON public.content_blocks FOR SELECT
  USING (
    is_published = true
    AND tenant_id IN (SELECT id FROM public.tenants WHERE is_active = true AND ends_at > NOW())
  );

CREATE POLICY "content_blocks_tenant_crud_own"
  ON public.content_blocks FOR ALL
  USING (tenant_id IN (SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()))
  WITH CHECK (tenant_id IN (SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()));

CREATE POLICY "content_blocks_admin_all"
  ON public.content_blocks FOR ALL
  USING (public.is_admin()) WITH CHECK (public.is_admin());

-- --- tenant_stats ---
DROP POLICY IF EXISTS "tenant_stats_public_read"     ON public.tenant_stats;
DROP POLICY IF EXISTS "tenant_stats_tenant_crud_own" ON public.tenant_stats;
DROP POLICY IF EXISTS "tenant_stats_admin_all"        ON public.tenant_stats;

CREATE POLICY "tenant_stats_public_read"
  ON public.tenant_stats FOR SELECT
  USING (tenant_id IN (SELECT id FROM public.tenants WHERE is_active = true AND ends_at > NOW()));

CREATE POLICY "tenant_stats_tenant_crud_own"
  ON public.tenant_stats FOR ALL
  USING (tenant_id IN (SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()))
  WITH CHECK (tenant_id IN (SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()));

CREATE POLICY "tenant_stats_admin_all"
  ON public.tenant_stats FOR ALL
  USING (public.is_admin()) WITH CHECK (public.is_admin());

-- --- tenant_testimonials ---
DROP POLICY IF EXISTS "tenant_testimonials_public_read"     ON public.tenant_testimonials;
DROP POLICY IF EXISTS "tenant_testimonials_tenant_crud_own" ON public.tenant_testimonials;
DROP POLICY IF EXISTS "tenant_testimonials_admin_all"        ON public.tenant_testimonials;

CREATE POLICY "tenant_testimonials_public_read"
  ON public.tenant_testimonials FOR SELECT
  USING (
    is_published = true
    AND tenant_id IN (SELECT id FROM public.tenants WHERE is_active = true AND ends_at > NOW())
  );

CREATE POLICY "tenant_testimonials_tenant_crud_own"
  ON public.tenant_testimonials FOR ALL
  USING (tenant_id IN (SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()))
  WITH CHECK (tenant_id IN (SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()));

CREATE POLICY "tenant_testimonials_admin_all"
  ON public.tenant_testimonials FOR ALL
  USING (public.is_admin()) WITH CHECK (public.is_admin());

-- --- tenant_faqs ---
DROP POLICY IF EXISTS "tenant_faqs_public_read"     ON public.tenant_faqs;
DROP POLICY IF EXISTS "tenant_faqs_tenant_crud_own" ON public.tenant_faqs;
DROP POLICY IF EXISTS "tenant_faqs_admin_all"        ON public.tenant_faqs;

CREATE POLICY "tenant_faqs_public_read"
  ON public.tenant_faqs FOR SELECT
  USING (
    is_published = true
    AND tenant_id IN (SELECT id FROM public.tenants WHERE is_active = true AND ends_at > NOW())
  );

CREATE POLICY "tenant_faqs_tenant_crud_own"
  ON public.tenant_faqs FOR ALL
  USING (tenant_id IN (SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()))
  WITH CHECK (tenant_id IN (SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()));

CREATE POLICY "tenant_faqs_admin_all"
  ON public.tenant_faqs FOR ALL
  USING (public.is_admin()) WITH CHECK (public.is_admin());

-- --- subscription_logs ---
DROP POLICY IF EXISTS "subscription_logs_tenant_read_own" ON public.subscription_logs;
DROP POLICY IF EXISTS "subscription_logs_admin_all"        ON public.subscription_logs;

CREATE POLICY "subscription_logs_tenant_read_own"
  ON public.subscription_logs FOR SELECT
  USING (tenant_id IN (SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()));

CREATE POLICY "subscription_logs_admin_all"
  ON public.subscription_logs FOR ALL
  USING (public.is_admin()) WITH CHECK (public.is_admin());

-- --- admin_users ---
DROP POLICY IF EXISTS "admin_users_admin_only" ON public.admin_users;

CREATE POLICY "admin_users_admin_only"
  ON public.admin_users FOR ALL
  USING (public.is_admin()) WITH CHECK (public.is_admin());

-- --- custom_themes ---
DROP POLICY IF EXISTS "custom_themes_public_read"           ON public.custom_themes;
DROP POLICY IF EXISTS "custom_themes_tenant_read_assigned"  ON public.custom_themes;
DROP POLICY IF EXISTS "custom_themes_admin_all"              ON public.custom_themes;

CREATE POLICY "custom_themes_public_read"
  ON public.custom_themes FOR SELECT
  USING (visibility = 'public' AND is_active = true);

CREATE POLICY "custom_themes_tenant_read_assigned"
  ON public.custom_themes FOR SELECT
  USING (
    id IN (
      SELECT theme_id FROM public.custom_theme_tenants
      WHERE tenant_id IN (SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid())
    )
  );

CREATE POLICY "custom_themes_admin_all"
  ON public.custom_themes FOR ALL
  USING (public.is_admin()) WITH CHECK (public.is_admin());

-- --- custom_theme_tenants ---
DROP POLICY IF EXISTS "custom_theme_tenants_tenant_read_own" ON public.custom_theme_tenants;
DROP POLICY IF EXISTS "custom_theme_tenants_admin_all"        ON public.custom_theme_tenants;

CREATE POLICY "custom_theme_tenants_tenant_read_own"
  ON public.custom_theme_tenants FOR SELECT
  USING (tenant_id IN (SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()));

CREATE POLICY "custom_theme_tenants_admin_all"
  ON public.custom_theme_tenants FOR ALL
  USING (public.is_admin()) WITH CHECK (public.is_admin());

-- --- visitor_events ---
DROP POLICY IF EXISTS "visitor_events_anyone_insert"  ON public.visitor_events;
DROP POLICY IF EXISTS "visitor_events_tenant_read_own" ON public.visitor_events;
DROP POLICY IF EXISTS "visitor_events_admin_read_all" ON public.visitor_events;

CREATE POLICY "visitor_events_anyone_insert"
  ON public.visitor_events FOR INSERT
  WITH CHECK (true);

CREATE POLICY "visitor_events_tenant_read_own"
  ON public.visitor_events FOR SELECT
  USING (tenant_id IN (SELECT tenant_id FROM public.tenant_users WHERE user_id = auth.uid()));

CREATE POLICY "visitor_events_admin_read_all"
  ON public.visitor_events FOR SELECT
  USING (public.is_admin());

-- ============================================================
-- PART 5: STORAGE BUCKET
-- ============================================================

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'tenants',
  'tenants',
  true,
  10485760,  -- 10 MB max per file
  ARRAY['image/jpeg','image/jpg','image/png','image/webp','image/svg+xml']
)
ON CONFLICT (id) DO NOTHING;

DROP POLICY IF EXISTS "tenants_storage_public_read"    ON storage.objects;
DROP POLICY IF EXISTS "tenants_storage_tenant_write"   ON storage.objects;
DROP POLICY IF EXISTS "tenants_storage_tenant_update"  ON storage.objects;
DROP POLICY IF EXISTS "tenants_storage_tenant_delete"  ON storage.objects;
DROP POLICY IF EXISTS "tenants_storage_admin_all"      ON storage.objects;

CREATE POLICY "tenants_storage_public_read"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'tenants');

CREATE POLICY "tenants_storage_tenant_write"
  ON storage.objects FOR INSERT
  WITH CHECK (
    bucket_id = 'tenants'
    AND (storage.foldername(name))[1] IN (
      SELECT tenant_id::text FROM public.tenant_users WHERE user_id = auth.uid()
    )
  );

CREATE POLICY "tenants_storage_tenant_update"
  ON storage.objects FOR UPDATE
  USING (
    bucket_id = 'tenants'
    AND (storage.foldername(name))[1] IN (
      SELECT tenant_id::text FROM public.tenant_users WHERE user_id = auth.uid()
    )
  );

CREATE POLICY "tenants_storage_tenant_delete"
  ON storage.objects FOR DELETE
  USING (
    bucket_id = 'tenants'
    AND (storage.foldername(name))[1] IN (
      SELECT tenant_id::text FROM public.tenant_users WHERE user_id = auth.uid()
    )
  );

CREATE POLICY "tenants_storage_admin_all"
  ON storage.objects FOR ALL
  USING (bucket_id = 'tenants' AND public.is_admin())
  WITH CHECK (bucket_id = 'tenants' AND public.is_admin());

-- ============================================================
-- PART 6: REGISTER SUPER ADMIN
-- الـ user_id هو الحساب المنشأ مسبقاً: ziyadadmin@wujood.com
-- ============================================================

INSERT INTO public.admin_users (user_id)
VALUES ('7a01761f-13b6-4471-b4cd-35ffd5cb70fb')
ON CONFLICT (user_id) DO NOTHING;

-- ============================================================
-- PART 7: SEED — 12 DEMO TENANTS
-- ============================================================

INSERT INTO public.tenants (
  id, slug, name_ar, name_en, sector, plan, is_active, starts_at, ends_at,
  phone, whatsapp, email, address_ar, social, current_template,
  about_ar, about_en, custom_domain, maps_url, whatsapp_note, created_at
) VALUES
(
  'a1fab100-0001-4000-8000-000000000001',
  'alfarabi',
  'مكتب الفارابي للاستشارات الهندسية',
  'Al-Farabi Engineering Consultants',
  'architecture', 'premium', true,
  '2025-09-01', '2026-09-01',
  '+966501234567', '+966501234567',
  'info@alfarabi-eng.sa',
  'الرياض، حي الورود، طريق الملك فهد',
  '{"instagram":"alfarabi.eng","twitter":"alfarabi_eng","linkedin":"alfarabi-engineering","snapchat":"","tiktok":""}',
  'modern',
  'مكتب الفارابي للاستشارات الهندسية مكتب سعودي متخصص في التصميم المعماري والإشراف الإنشائي، تأسس عام 1432هـ ويضم نخبة من المهندسين والمعماريين. نقدم خدماتنا للقطاعين العام والخاص بمعايير دولية وحسّ محلي عميق، ونؤمن أن المعمار الجيد يبدأ من فهم المكان والناس قبل الخط الأول على الورق.',
  'Al-Farabi is a Saudi architecture and engineering consultancy founded in 2011, specializing in architectural design and construction supervision across public and private sectors.',
  'alfarabi-eng.com',
  'https://maps.google.com/?q=24.7136,46.6753',
  'يسعدنا تلقي استفساراتكم',
  '2024-09-01'
),
(
  'a1fab100-0002-4000-8000-000000000002',
  'darbinaa',
  'شركة دار البناء للمقاولات',
  'Dar Al-Binaa Construction',
  'contractor', 'pro', true,
  '2024-12-15', '2025-12-15',
  '+966502345678', '+966502345678',
  'info@darbinaa.sa',
  'جدة، حي السلامة',
  '{"instagram":"darbinaa","twitter":"","linkedin":"","snapchat":"","tiktok":""}',
  'classic',
  'شركة دار البناء للمقاولات شركة سعودية متخصصة في تنفيذ المشاريع الإنشائية السكنية والتجارية بأعلى معايير الجودة.',
  'Dar Al-Binaa is a Saudi construction company specializing in residential and commercial projects.',
  NULL, NULL, 'نرحب باستفساراتكم في أي وقت',
  '2024-12-15'
),
(
  'a1fab100-0003-4000-8000-000000000003',
  'alabraj',
  'مجموعة الأبراج للتطوير العقاري',
  'Al-Abraj Real Estate Group',
  'realestate', 'premium', true,
  '2025-03-20', '2026-03-20',
  '+966503456789', '+966503456789',
  'info@alabraj.sa',
  'الرياض، طريق العليا',
  '{"instagram":"alabraj.sa","twitter":"alabraj_re","linkedin":"","snapchat":"","tiktok":""}',
  'luxury',
  'مجموعة الأبراج للتطوير العقاري رائدة في تطوير المجمعات السكنية والتجارية في المملكة، بخبرة تمتد لأكثر من 15 عاماً.',
  'Al-Abraj is a leading real estate developer in Saudi Arabia with over 15 years of experience.',
  'alabraj.sa', NULL, 'للاستفسار عن الوحدات المتاحة',
  '2025-03-20'
),
(
  'a1fab100-0004-4000-8000-000000000004',
  'nawa-studio',
  'استوديو نوى للديكور الداخلي',
  'Nawa Interior Design Studio',
  'interior', 'pro', true,
  '2024-08-10', '2025-08-10',
  '+966504567890', '+966504567890',
  'hello@nawa-studio.sa',
  'الرياض، حي المرسلات',
  '{"instagram":"nawa.studio","twitter":"","linkedin":"","snapchat":"nawastudio","tiktok":"nawastudio"}',
  'minimal',
  'استوديو نوى للديكور الداخلي — نُحوّل المساحات إلى تجارب بصرية فريدة تعكس هوية أصحابها وتُلبّي احتياجاتهم اليومية.',
  'Nawa Studio transforms spaces into unique visual experiences that reflect their owners identity.',
  NULL, NULL, 'شاركينا صور مساحتك',
  '2024-08-10'
),
(
  'a1fab100-0005-4000-8000-000000000005',
  'fahad-photo',
  'فهد الشهري للتصوير',
  'Fahad Al-Shahri Photography',
  'photo', 'basic', true,
  '2024-07-05', '2025-07-05',
  '+966505678901', '+966505678901',
  'fahad@photo.sa',
  'الدمام، حي الفيصلية',
  '{"instagram":"fahad.photo","twitter":"","linkedin":"","snapchat":"fahad_captures","tiktok":"fahad_photo"}',
  'studio',
  'مصوّر سعودي محترف متخصص في التصوير المعماري وتصوير الأفراح والمناسبات والبورتريه.',
  'Professional Saudi photographer specializing in architectural photography, weddings, and portraits.',
  NULL, NULL, 'للحجز والاستفسار',
  '2024-07-05'
),
(
  'a1fab100-0006-4000-8000-000000000006',
  'zahrani-law',
  'مكتب الزهراني للمحاماة',
  'Al-Zahrani Law Firm',
  'legal', 'pro', false,
  '2024-06-01', '2025-06-01',
  '+966506789012', '+966506789012',
  'info@zahrani-law.sa',
  'الرياض، مركز الملك عبدالعزيز',
  '{"instagram":"","twitter":"zahrani_law","linkedin":"zahrani-law","snapchat":"","tiktok":""}',
  'classic',
  'مكتب الزهراني للمحاماة والاستشارات القانونية — خبرة قانونية متخصصة في النزاعات التجارية والعقود والأحوال الشخصية.',
  'Al-Zahrani Law Firm — specialized in commercial disputes, contracts, and personal status law.',
  NULL, NULL, NULL,
  '2024-06-01'
),
(
  'a1fab100-0007-4000-8000-000000000007',
  'elite-clinic',
  'عيادات النخبة الطبية',
  'Elite Medical Clinics',
  'medical', 'premium', true,
  '2025-01-30', '2026-01-30',
  '+966507890123', '+966507890123',
  'info@elite-clinic.sa',
  'الرياض، حي العليا',
  '{"instagram":"elite.clinics","twitter":"","linkedin":"elite-clinics","snapchat":"","tiktok":""}',
  'minimal',
  'عيادات النخبة الطبية — مجموعة من التخصصات الطبية تحت سقف واحد، نقدم رعاية صحية متكاملة بمعايير دولية في بيئة مريحة.',
  'Elite Medical Clinics — a group of medical specialties under one roof, providing integrated healthcare.',
  'elite-clinics.sa', NULL, 'للحجز والاستفسار',
  '2025-01-30'
),
(
  'a1fab100-0008-4000-8000-000000000008',
  'rowad-eng',
  'مكتب الرواد الهندسي',
  'Al-Rowad Engineering',
  'architecture', 'basic', true,
  '2024-06-15', '2025-06-15',
  '+966508901234', '+966508901234',
  'info@rowad-eng.sa',
  'جدة، حي النزهة',
  '{"instagram":"rowad.eng","twitter":"","linkedin":"","snapchat":"","tiktok":""}',
  'heritage',
  'مكتب الرواد الهندسي مكتب هندسي متخصص في التصميم المعماري للمشاريع السكنية والتجارية الصغيرة والمتوسطة.',
  'Al-Rowad Engineering specializes in architectural design for small and medium residential and commercial projects.',
  NULL, NULL, NULL,
  '2024-06-15'
),
(
  'a1fab100-0009-4000-8000-000000000009',
  'golden-arch',
  'شركة المعمار الذهبي',
  'Golden Architecture Co.',
  'architecture', 'pro', true,
  '2025-04-22', '2026-04-22',
  '+966509012345', '+966509012345',
  'info@golden-arch.sa',
  'الرياض، طريق التخصصي',
  '{"instagram":"golden_arch","twitter":"golden_arch","linkedin":"","snapchat":"","tiktok":""}',
  'modern',
  'شركة المعمار الذهبي — تصاميم معمارية راقية تجمع بين الأصالة السعودية والمعاصرة العالمية لمشاريع فاخرة.',
  'Golden Architecture — premium designs blending Saudi heritage with contemporary aesthetics.',
  NULL, NULL, 'للمشاريع الفاخرة فقط',
  '2025-04-22'
),
(
  'a1fab100-000a-4000-8000-000000000010',
  'khat-studio',
  'استوديو خط للديكور',
  'Khat Interior Studio',
  'interior', 'basic', true,
  '2025-02-18', '2026-02-18',
  '+966510123456', '+966510123456',
  'hello@khat-studio.sa',
  'جدة، حي الروضة',
  '{"instagram":"khat.studio","twitter":"","linkedin":"","snapchat":"khat_studio","tiktok":""}',
  'studio',
  'استوديو خط للديكور الداخلي — نُؤمن بأن التفاصيل الصغيرة تصنع الفرق الكبير، ونضع بصمتنا في كل مشروع.',
  'Khat Studio believes that small details make a big difference in interior design.',
  NULL, NULL, NULL,
  '2025-02-18'
),
(
  'a1fab100-000b-4000-8000-000000000011',
  'house-group',
  'مجموعة البيت المعماري',
  'House Architecture Group',
  'architecture', 'pro', true,
  '2024-06-04', '2026-06-04',
  '+966511234567', '+966511234567',
  'info@house-group.sa',
  'الرياض، حي الملز',
  '{"instagram":"house.arch","twitter":"","linkedin":"house-arch-group","snapchat":"","tiktok":""}',
  'classic',
  'مجموعة البيت المعماري — فريق متكامل من المعماريين والمهندسين والمصممين يعمل بروح الفريق الواحد لتحقيق رؤية العميل.',
  'House Architecture Group — an integrated team delivering exceptional architectural solutions.',
  NULL, NULL, NULL,
  '2024-06-04'
),
(
  'a1fab100-000c-4000-8000-000000000012',
  'qimah',
  'مكاتب القمة الاستشارية',
  'Qimah Consulting',
  'general', 'basic', false,
  '2024-05-20', '2025-05-20',
  '+966512345678', '+966512345678',
  'info@qimah.sa',
  'الدمام، حي الشاطئ',
  '{"instagram":"","twitter":"","linkedin":"qimah-consulting","snapchat":"","tiktok":""}',
  'modern',
  'مكاتب القمة الاستشارية — خدمات استشارية متنوعة في إدارة المشاريع والتخطيط الاستراتيجي.',
  'Qimah Consulting provides diverse consulting services in project management and strategic planning.',
  NULL, NULL, NULL,
  '2024-05-20'
)
ON CONFLICT (slug) DO NOTHING;

-- ============================================================
-- PART 8: SEED — PROJECTS FOR ALFARABI (8 projects)
-- ============================================================

INSERT INTO public.projects (
  id, tenant_id, title_ar, title_en, description_ar,
  category, location, year, is_featured, status,
  area_sqm, rooms, bathrooms, display_order, tags
) VALUES
(
  'b0000001-0001-4000-8000-000000000001',
  'a1fab100-0001-4000-8000-000000000001',
  'مجمع الواحة السكني',
  'Al-Waha Residential Compound',
  'مجمع سكني متكامل يضم 45 وحدة سكنية متنوعة، صُمِّم بأسلوب معماري عصري يمزج بين الخصوصية العائلية ومتطلبات الحياة الحديثة. يشتمل المجمع على مناطق ترفيهية وحدائق داخلية ومواقف خاصة.',
  'سكني', 'الرياض - حي الياسمين', 2024, true, 'مكتمل',
  18500, NULL, NULL, 1, ARRAY['سكني','فلل','مجمع']
),
(
  'b0000001-0002-4000-8000-000000000002',
  'a1fab100-0001-4000-8000-000000000001',
  'برج النخيل التجاري',
  'Al-Nakheel Commercial Tower',
  'برج تجاري من 22 طابقاً في قلب المنطقة المالية بالرياض. يتضمن مساحات مكتبية مرنة، طابق تجاري في الأرضية، ومنصة مشاهدة في الطابق الأعلى. يُعدّ من أكثر المشاريع الطموحة في محفظة المكتب.',
  'تجاري', 'الرياض - المركز المالي', 2024, true, 'تحت الإنشاء',
  42000, NULL, NULL, 2, ARRAY['تجاري','برج','مكاتب']
),
(
  'b0000001-0003-4000-8000-000000000003',
  'a1fab100-0001-4000-8000-000000000001',
  'مدرسة الرواد الأهلية',
  'Al-Rowad Private School',
  'مبنى مدرسي متكامل بطاقة 1200 طالب، صُمِّم وفق أحدث معايير البيئات التعليمية. يشتمل على قاعات متعددة الأغراض، مختبرات علمية، وملاعب مفتوحة ومغطاة.',
  'تعليمي', 'جدة - حي الزهراء', 2023, true, 'مكتمل',
  12000, NULL, NULL, 3, ARRAY['تعليمي','مدرسة']
),
(
  'b0000001-0004-4000-8000-000000000004',
  'a1fab100-0001-4000-8000-000000000001',
  'فيلا الورود الخاصة',
  'Al-Wurood Private Villa',
  'فيلا خاصة فاخرة تجمع بين الطراز الكلاسيكي والنفَس المعاصر. تتوزع على 3 طوابق بمساحة 850 م²، وتشتمل على مجلس خارجي، حوض سباحة، وحديقة خاصة محاطة بسور زجاجي.',
  'سكني', 'الرياض - حي الورود', 2024, true, 'مكتمل',
  850, 6, 7, 4, ARRAY['فيلا','سكني','فاخر']
),
(
  'b0000001-0005-4000-8000-000000000005',
  'a1fab100-0001-4000-8000-000000000001',
  'مستشفى الأمير سلطان',
  'Prince Sultan Hospital Extension',
  'توسعة للمبنى الرئيسي لمستشفى الأمير سلطان بالدمام بمساحة 28,000 م²، تضم أجنحة استشفاء جديدة ومركز للطوارئ ومواقف متعددة الطوابق.',
  'صحي', 'الدمام', 2023, false, 'مكتمل',
  28000, NULL, NULL, 5, ARRAY['صحي','مستشفى','توسعة']
),
(
  'b0000001-0006-4000-8000-000000000006',
  'a1fab100-0001-4000-8000-000000000001',
  'مجمع الياسمين التجاري',
  'Yasmin Commercial Plaza',
  'مجمع تجاري بطابقين على مساحة 9,500 م² بالرياض، يضم 64 محلاً تجارياً ومطاعم ومنطقة جلوس خارجية. صُمِّم بواجهات زجاجية تعكس الضوء الطبيعي.',
  'تجاري', 'الرياض', 2023, false, 'مكتمل',
  9500, NULL, NULL, 6, ARRAY['تجاري','مجمع']
),
(
  'b0000001-0007-4000-8000-000000000007',
  'a1fab100-0001-4000-8000-000000000001',
  'مسجد الفرقان',
  'Al-Furqan Mosque',
  'مسجد جامع بطاقة 1,800 مصلٍّ، يجمع بين العمارة الإسلامية الأصيلة واشتراطات الكود السعودي الحديث. يتميز بمنارتين وقبة مركزية وتهوية طبيعية متقدمة.',
  'ديني', 'الرياض', 2022, false, 'مكتمل',
  2100, NULL, NULL, 7, ARRAY['ديني','مسجد']
),
(
  'b0000001-0008-4000-8000-000000000008',
  'a1fab100-0001-4000-8000-000000000001',
  'استراحة الصحراء',
  'Desert Retreat',
  'استراحة سياحية فاخرة في العلا، مستوحاة من العمارة الصخرية المحلية. تتضمن 4 غرف نوم، مجلس مفتوح يطل على الجبال، وحمام سباحة لانهائي.',
  'سكني', 'العلا', 2024, false, 'مكتمل',
  1800, 4, 4, 8, ARRAY['سكني','استراحة','سياحي']
)
ON CONFLICT (id) DO NOTHING;

-- ============================================================
-- PART 9: SEED — CONTENT BLOCKS FOR ALFARABI
-- ============================================================

INSERT INTO public.content_blocks (tenant_id, type, title, description, icon, display_order, is_published)
VALUES
  -- الخدمات
  ('a1fab100-0001-4000-8000-000000000001', 'service',
   'التصميم المعماري',
   'حلول تصميمية متكاملة من المخطط الأولي إلى المخططات التنفيذية الكاملة بما فيها ملفات BIM',
   'cube', 1, true),
  ('a1fab100-0001-4000-8000-000000000001', 'service',
   'الإشراف الإنشائي',
   'إشراف ميداني دقيق على كل مراحل التنفيذ مع تقارير أسبوعية وصور ميدانية لصاحب المشروع',
   'shield', 2, true),
  ('a1fab100-0001-4000-8000-000000000001', 'service',
   'دراسات الجدوى',
   'دراسات فنية واقتصادية مفصّلة قبل بدء أي مشروع لضمان القرار الصحيح',
   'bar', 3, true),
  ('a1fab100-0001-4000-8000-000000000001', 'service',
   'التصميم الداخلي',
   'تنسيق داخلي ينسجم مع الهوية المعمارية للمشروع من اختيار المواد إلى التشطيبات النهائية',
   'palette', 4, true),
  -- المميزات
  ('a1fab100-0001-4000-8000-000000000001', 'feature',
   '14 سنة خبرة',
   'منذ 2011 ونحن نُسلّم بنفس الجودة والالتزام لكل عميل بصرف النظر عن حجم المشروع',
   'star', 1, true),
  ('a1fab100-0001-4000-8000-000000000001', 'feature',
   'فريق سعودي بالكامل',
   'مهندسون ومعماريون متخرجون من الجامعات السعودية والدولية الرائدة',
   'users', 2, true),
  ('a1fab100-0001-4000-8000-000000000001', 'feature',
   'كود البناء السعودي',
   'كل مشاريعنا متوافقة مع SBC بالكامل — لا اختصارات ولا مخاطر تنظيمية',
   'shield', 3, true),
  ('a1fab100-0001-4000-8000-000000000001', 'feature',
   'تسليم في الموعد',
   '94% من مشاريعنا تُسلّم في الموعد المتفق عليه — نُدير الجدول الزمني بجدية تامة',
   'clock', 4, true);

-- ============================================================
-- PART 10: SEED — STATS FOR ALFARABI
-- ============================================================

INSERT INTO public.tenant_stats (tenant_id, value, prefix, suffix, label, display_order)
VALUES
  ('a1fab100-0001-4000-8000-000000000001', 14,  NULL, '+', 'سنة خبرة',     1),
  ('a1fab100-0001-4000-8000-000000000001', 220, NULL, '+', 'مشروع منجز',   2),
  ('a1fab100-0001-4000-8000-000000000001', 38,  NULL, NULL,'جائزة وتكريم', 3),
  ('a1fab100-0001-4000-8000-000000000001', 96,  NULL, '%', 'رضا العملاء',  4);

-- ============================================================
-- PART 11: SEED — TESTIMONIALS FOR ALFARABI
-- ============================================================

INSERT INTO public.tenant_testimonials (tenant_id, client_name, client_role, text, rating, display_order, is_published)
VALUES
  (
    'a1fab100-0001-4000-8000-000000000001',
    'م. عبدالله الراجحي',
    'مدير عام، شركة الراجحي للاستثمار',
    'تعاملنا مع الفارابي على ثلاثة مشاريع كبرى. الجودة والالتزام بالمواعيد لم يخذلانا ولا مرة.',
    5, 1, true
  ),
  (
    'a1fab100-0001-4000-8000-000000000001',
    'أ. منى السبيعي',
    'مالكة فيلا خاصة',
    'تصميم فاق التوقعات. الفريق صبور جداً واستوعب كل تعديلاتي حتى وصلنا للنتيجة المثالية.',
    5, 2, true
  ),
  (
    'a1fab100-0001-4000-8000-000000000001',
    'د. سعد القحطاني',
    'رئيس مجلس إدارة، مدارس الرواد',
    'مشروع المدرسة كان معقداً ومليئاً بالاشتراطات. أنجزوه بمرونة عالية ودقة هندسية ممتازة.',
    5, 3, true
  );

-- ============================================================
-- PART 12: SEED — FAQs FOR ALFARABI
-- ============================================================

INSERT INTO public.tenant_faqs (tenant_id, question, answer, display_order, is_published)
VALUES
  (
    'a1fab100-0001-4000-8000-000000000001',
    'ما المناطق التي يخدمها مكتبكم؟',
    'نخدم جميع مناطق المملكة العربية السعودية، مع تركيز خاص على الرياض وجدة والدمام.',
    1, true
  ),
  (
    'a1fab100-0001-4000-8000-000000000001',
    'كم تستغرق المرحلة التصميمية للفيلا؟',
    'عادةً ما بين 6 إلى 10 أسابيع للفيلا الخاصة، حسب درجة التخصيص ومدى تفاعل العميل في مراجعات التصميم.',
    2, true
  ),
  (
    'a1fab100-0001-4000-8000-000000000001',
    'هل تشرفون على التنفيذ بعد التصميم؟',
    'نعم، نقدم خدمة الإشراف الإنشائي الكاملة كخدمة مستقلة أو مكملة لخدمة التصميم.',
    3, true
  ),
  (
    'a1fab100-0001-4000-8000-000000000001',
    'كيف يتم احتساب الأتعاب؟',
    'نسبة من قيمة المشروع للتصميم، ورسوم شهرية ثابتة للإشراف. نرسل عرضاً تفصيلياً بعد الاجتماع الأول.',
    4, true
  );

-- ============================================================
-- PART 13: SEED — SUBSCRIPTION LOGS
-- ============================================================

INSERT INTO public.subscription_logs (tenant_id, action, plan, amount, notes, performed_at)
VALUES
  -- الفارابي: تفعيل → ترقية → تجديد
  ('a1fab100-0001-4000-8000-000000000001', 'create',  'pro',     2000, 'تحويل #0011 — تفعيل أولي',              '2023-09-01'),
  ('a1fab100-0001-4000-8000-000000000001', 'upgrade', 'premium', 1500, 'فرق ترقية من Pro إلى Premium',          '2024-12-10'),
  ('a1fab100-0001-4000-8000-000000000001', 'renewal', 'premium', 3500, 'تحويل #4827 — تجديد سنوي عبر الراجحي', '2025-09-01'),
  -- دار البناء
  ('a1fab100-0002-4000-8000-000000000002', 'create',  'pro',     2000, 'تحويل #0022', '2024-12-15'),
  -- الأبراج
  ('a1fab100-0003-4000-8000-000000000003', 'create',  'premium', 3500, 'تحويل #0033', '2025-03-20'),
  -- نوى ستوديو
  ('a1fab100-0004-4000-8000-000000000004', 'create',  'pro',     2000, 'تحويل #0044', '2024-08-10'),
  -- فهد الشهري
  ('a1fab100-0005-4000-8000-000000000005', 'create',  'basic',   1200, 'تحويل #0055', '2024-07-05'),
  -- الزهراني (موقوف)
  ('a1fab100-0006-4000-8000-000000000006', 'create',  'pro',     2000, 'تحويل #0066',            '2024-06-01'),
  ('a1fab100-0006-4000-8000-000000000006', 'suspend', 'pro',     NULL, 'إيقاف بعد انتهاء المدة', '2025-06-02'),
  -- عيادات النخبة
  ('a1fab100-0007-4000-8000-000000000007', 'create',  'premium', 3500, 'تحويل #0077', '2025-01-30'),
  -- الرواد الهندسي
  ('a1fab100-0008-4000-8000-000000000008', 'create',  'basic',   1200, 'تحويل #0088', '2024-06-15'),
  -- المعمار الذهبي
  ('a1fab100-0009-4000-8000-000000000009', 'create',  'pro',     2000, 'تحويل #0099', '2025-04-22'),
  -- خط ستوديو
  ('a1fab100-000a-4000-8000-000000000010', 'create',  'basic',   1200, 'تحويل #0100', '2025-02-18'),
  -- مجموعة البيت
  ('a1fab100-000b-4000-8000-000000000011', 'create',  'pro',     2000, 'تحويل #0110', '2024-06-04'),
  -- القمة (موقوف)
  ('a1fab100-000c-4000-8000-000000000012', 'create',  'basic',   1200, 'تحويل #0120',            '2024-05-20'),
  ('a1fab100-000c-4000-8000-000000000012', 'suspend', 'basic',   NULL, 'إيقاف بعد انتهاء المدة', '2025-05-21');

-- ============================================================
-- PART 14: SEED — DEMO VISITOR EVENTS (للفارابي)
-- ============================================================

INSERT INTO public.visitor_events (tenant_id, path, referrer_host, device_type, country_code, user_agent_hash, created_at)
VALUES
  ('a1fab100-0001-4000-8000-000000000001', '/',           'google.com',    'mobile',  'SA', 'h1a2b3', NOW() - INTERVAL '1 day'),
  ('a1fab100-0001-4000-8000-000000000001', '/projects',   'google.com',    'desktop', 'SA', 'h4c5d6', NOW() - INTERVAL '1 day'),
  ('a1fab100-0001-4000-8000-000000000001', '/',           NULL,            'mobile',  'SA', 'h7e8f9', NOW() - INTERVAL '2 days'),
  ('a1fab100-0001-4000-8000-000000000001', '/projects/b0000001-0001-4000-8000-000000000001', 'instagram.com', 'mobile', 'SA', 'ha1b2c', NOW() - INTERVAL '2 days'),
  ('a1fab100-0001-4000-8000-000000000001', '/contact',    'twitter.com',   'desktop', 'SA', 'hd3e4f', NOW() - INTERVAL '3 days'),
  ('a1fab100-0001-4000-8000-000000000001', '/',           'linkedin.com',  'desktop', 'SA', 'hg5h6i', NOW() - INTERVAL '3 days'),
  ('a1fab100-0001-4000-8000-000000000001', '/',           'google.com',    'tablet',  'SA', 'hj7k8l', NOW() - INTERVAL '4 days'),
  ('a1fab100-0001-4000-8000-000000000001', '/projects',   NULL,            'mobile',  'SA', 'hm9n0o', NOW() - INTERVAL '4 days'),
  ('a1fab100-0001-4000-8000-000000000001', '/',           'google.com',    'mobile',  'SA', 'hp1q2r', NOW() - INTERVAL '5 days'),
  ('a1fab100-0001-4000-8000-000000000001', '/projects/b0000001-0002-4000-8000-000000000002', 'google.com', 'desktop', 'SA', 'hs3t4u', NOW() - INTERVAL '5 days'),
  ('a1fab100-0001-4000-8000-000000000001', '/contact',    'google.com',    'mobile',  'SA', 'hv5w6x', NOW() - INTERVAL '6 days'),
  ('a1fab100-0001-4000-8000-000000000001', '/',           'snapchat.com',  'mobile',  'SA', 'hy7z8a', NOW() - INTERVAL '7 days'),
  ('a1fab100-0001-4000-8000-000000000001', '/',           'google.com',    'mobile',  'SA', 'hb9c0d', NOW() - INTERVAL '7 days'),
  ('a1fab100-0001-4000-8000-000000000001', '/projects',   'instagram.com', 'mobile',  'SA', 'he1f2g', NOW() - INTERVAL '8 days'),
  ('a1fab100-0001-4000-8000-000000000001', '/',           NULL,            'desktop', 'SA', 'hh3i4j', NOW() - INTERVAL '8 days'),
  ('a1fab100-0001-4000-8000-000000000001', '/',           'google.com',    'mobile',  'AE', 'hk5l6m', NOW() - INTERVAL '9 days'),
  ('a1fab100-0001-4000-8000-000000000001', '/projects',   'google.com',    'mobile',  'SA', 'hn7o8p', NOW() - INTERVAL '10 days'),
  ('a1fab100-0001-4000-8000-000000000001', '/contact',    NULL,            'desktop', 'SA', 'hq9r0s', NOW() - INTERVAL '10 days'),
  ('a1fab100-0001-4000-8000-000000000001', '/',           'google.com',    'mobile',  'SA', 'ht1u2v', NOW() - INTERVAL '14 days'),
  ('a1fab100-0001-4000-8000-000000000001', '/',           'twitter.com',   'desktop', 'SA', 'hw3x4y', NOW() - INTERVAL '20 days'),
  ('a1fab100-0001-4000-8000-000000000001', '/projects',   'instagram.com', 'mobile',  'SA', 'hz5a6b', NOW() - INTERVAL '25 days'),
  ('a1fab100-0001-4000-8000-000000000001', '/',           'google.com',    'mobile',  'KW', 'hc7d8e', NOW() - INTERVAL '28 days');

COMMIT;

-- ============================================================
-- تحقق: عدد السجلات في كل جدول
-- ============================================================
SELECT 'tenants'             AS t, COUNT(*) AS n FROM public.tenants
UNION ALL
SELECT 'projects',                  COUNT(*) FROM public.projects
UNION ALL
SELECT 'content_blocks',            COUNT(*) FROM public.content_blocks
UNION ALL
SELECT 'tenant_stats',              COUNT(*) FROM public.tenant_stats
UNION ALL
SELECT 'tenant_testimonials',       COUNT(*) FROM public.tenant_testimonials
UNION ALL
SELECT 'tenant_faqs',               COUNT(*) FROM public.tenant_faqs
UNION ALL
SELECT 'subscription_logs',         COUNT(*) FROM public.subscription_logs
UNION ALL
SELECT 'admin_users',               COUNT(*) FROM public.admin_users
UNION ALL
SELECT 'visitor_events',            COUNT(*) FROM public.visitor_events
ORDER BY t;
