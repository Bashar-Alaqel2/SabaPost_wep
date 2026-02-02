-- 1. إنشاء جدول الشاشات (Screens)
create table if not exists screens (
    device_id text primary key,
    ip_address text,
    status text default 'pending',
    name text default 'شاشة جديدة',
    last_ping timestamp
    with
        time zone default now()
);

-- 2. إنشاء جدول المحتوى (Playlist)
create table if not exists playlist (
    id uuid default gen_random_uuid () primary key,
    url text not null,
    type text not null,
    duration int default 5000,
    target_screen_id text default 'all',
    created_at timestamp
    with
        time zone default now()
);

-- 3. إنشاء جدول الإعدادات (Settings)
create table if not exists settings (
    key text primary key,
    value text
);

-- إضافة قيمة افتراضية لشريط الأخبار
insert into
    settings (key, value)
values (
        'news_ticker',
        'نظام سبأ ميديا - مرحبا بكم'
    ) on conflict (key) do nothing;

-- 4. تفعيل Realtime (حذف القديم أولاً لتجنب الأخطاء)
drop publication if exists supabase_realtime;

create publication supabase_realtime for
table screens,
playlist,
settings;

-- 5. التخزين (Storage)
insert into
    storage.buckets (id, name, public)
values ('media', 'media', true) on conflict (id) do nothing;

-- 6. السياسات الأمنية (تنظيف القديم ثم إنشاء الجديد)
alter table screens enable row level security;

alter table playlist enable row level security;

alter table settings enable row level security;

-- حذف السياسات القديمة لتجنب خطأ "already exists"
drop policy if exists "Public Access Screens" on screens;

drop policy if exists "Public Access Playlist" on playlist;

drop policy if exists "Public Access Settings" on settings;

drop policy if exists "Public Access Storage" on storage.objects;

-- إنشاء السياسات من جديد
create policy "Public Access Screens" on screens for all using (true)
with
    check (true);

create policy "Public Access Playlist" on playlist for all using (true)
with
    check (true);

create policy "Public Access Settings" on settings for all using (true)
with
    check (true);

create policy "Public Access Storage" on storage.objects for all using (bucket_id = 'media');

-- 1. تعطيل حماية RLS مؤقتاً للتأكد من أن المشكلة ليست منها
alter table screens disable row level security;

alter table playlist disable row level security;

alter table settings disable row level security;

-- 2. أو بدلاً من التعطيل، ننشئ سياسات سماح شاملة (لضمان العمل)
drop policy if exists "Allow All Screens" on screens;

create policy "Allow All Screens" on screens for all using (true)
with
    check (true);

drop policy if exists "Allow All Playlist" on playlist;

create policy "Allow All Playlist" on playlist for all using (true)
with
    check (true);

drop policy if exists "Allow All Settings" on settings;

create policy "Allow All Settings" on settings for all using (true)
with
    check (true);