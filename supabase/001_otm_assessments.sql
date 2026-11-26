-- OTM me'yoriy muvofiqlik platformasi: baholashlarni saqlash
create extension if not exists pgcrypto with schema extensions;

create table if not exists public.otm_assessments (
  id uuid primary key default gen_random_uuid(),
  name text not null default '',
  data jsonb not null default '{}'::jsonb,
  summary jsonb not null default '{}'::jsonb,
  edit_key_hash text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint otm_data_size check (octet_length(data::text) < 400000),
  constraint otm_name_len check (char_length(name) <= 300)
);

-- To'g'ridan-to'g'ri kirish yopiq: faqat quyidagi funksiyalar orqali
alter table public.otm_assessments enable row level security;
revoke all on public.otm_assessments from anon, authenticated;

create or replace function public.otm_list()
returns table(id uuid, name text, summary jsonb, created_at timestamptz, updated_at timestamptz)
language sql stable security definer set search_path = '' as $$
  select a.id, a.name, a.summary, a.created_at, a.updated_at
  from public.otm_assessments a order by a.updated_at desc limit 500;
$$;

create or replace function public.otm_get(p_id uuid)
returns table(id uuid, name text, data jsonb, summary jsonb, updated_at timestamptz)
language sql stable security definer set search_path = '' as $$
  select a.id, a.name, a.data, a.summary, a.updated_at
  from public.otm_assessments a where a.id = p_id;
$$;

create or replace function public.otm_create(p_name text, p_data jsonb, p_summary jsonb)
returns table(id uuid, edit_key text)
language plpgsql volatile security definer set search_path = '' as $$
declare k text := encode(extensions.gen_random_bytes(18), 'hex'); nid uuid;
begin
  insert into public.otm_assessments(name, data, summary, edit_key_hash)
  values (left(coalesce(p_name,''),300), coalesce(p_data,'{}'), coalesce(p_summary,'{}'),
          encode(extensions.digest(k, 'sha256'), 'hex'))
  returning otm_assessments.id into nid;
  return query select nid, k;
end $$;

create or replace function public.otm_update(p_id uuid, p_key text, p_name text, p_data jsonb, p_summary jsonb)
returns boolean
language plpgsql volatile security definer set search_path = '' as $$
declare n int;
begin
  update public.otm_assessments a
     set name = left(coalesce(p_name,''),300), data = coalesce(p_data,'{}'),
         summary = coalesce(p_summary,'{}'), updated_at = now()
   where a.id = p_id and a.edit_key_hash = encode(extensions.digest(coalesce(p_key,''), 'sha256'), 'hex');
  get diagnostics n = row_count;
  return n = 1;
end $$;

create or replace function public.otm_delete(p_id uuid, p_key text)
returns boolean
language plpgsql volatile security definer set search_path = '' as $$
declare n int;
begin
  delete from public.otm_assessments a
   where a.id = p_id and a.edit_key_hash = encode(extensions.digest(coalesce(p_key,''), 'sha256'), 'hex');
  get diagnostics n = row_count;
  return n = 1;
end $$;

revoke all on function public.otm_list() from public;
revoke all on function public.otm_get(uuid) from public;
revoke all on function public.otm_create(text, jsonb, jsonb) from public;
revoke all on function public.otm_update(uuid, text, text, jsonb, jsonb) from public;
revoke all on function public.otm_delete(uuid, text) from public;
grant execute on function public.otm_list() to anon, authenticated;
grant execute on function public.otm_get(uuid) to anon, authenticated;
grant execute on function public.otm_create(text, jsonb, jsonb) to anon, authenticated;
grant execute on function public.otm_update(uuid, text, text, jsonb, jsonb) to anon, authenticated;
grant execute on function public.otm_delete(uuid, text) to anon, authenticated;
