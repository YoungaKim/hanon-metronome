-- 하농 메트로놈: 기기 사이 연습 기록 맞추기
-- 표는 직접 읽거나 쓸 수 없고(RLS, 정책 없음), 아래 두 함수로만 접근한다.
-- 함수는 "동기화 코드"(기기에만 있는 긴 무작위 문자열)의 해시로 기록 공간을 가른다.
-- 그래서 페이지 주소나 공개 키만 아는 사람은 다른 사람의 기록을 읽거나 고칠 수 없다.
create table if not exists public.hanon_docs(
  space text not null,
  kind text not null check (kind in ('piece','session')),
  id text not null check (length(id) between 1 and 64),
  data jsonb not null default '{}'::jsonb,
  deleted boolean not null default false,
  updated_at timestamptz not null default now(),
  primary key (space, kind, id)
);
create index if not exists hanon_docs_space_updated on public.hanon_docs(space, updated_at);
alter table public.hanon_docs enable row level security;
revoke all on public.hanon_docs from anon, authenticated;

create or replace function public.hanon_space(code text) returns text
language sql immutable set search_path = '' as $$
  select encode(pg_catalog.sha256(convert_to(code, 'UTF8')), 'hex')
$$;
revoke execute on function public.hanon_space(text) from public, anon, authenticated;

create or replace function public.hanon_pull(code text, since timestamptz)
returns table(kind text, id text, data jsonb, deleted boolean, updated_at timestamptz)
language plpgsql security definer set search_path = '' as $$
begin
  if code is null or length(code) < 32 then raise exception 'invalid code'; end if;
  return query
    select d.kind, d.id, d.data, d.deleted, d.updated_at
    from public.hanon_docs d
    where d.space = public.hanon_space(code) and d.updated_at >= coalesce(since, 'epoch'::timestamptz)
    order by d.updated_at
    limit 5000;
end $$;

create or replace function public.hanon_push(code text, docs jsonb)
returns timestamptz
language plpgsql security definer set search_path = '' as $$
declare sp text; n int;
begin
  if code is null or length(code) < 32 then raise exception 'invalid code'; end if;
  if jsonb_typeof(docs) <> 'array' or jsonb_array_length(docs) > 1000 then raise exception 'invalid docs'; end if;
  if length(docs::text) > 2000000 then raise exception 'too large'; end if;
  sp := public.hanon_space(code);
  select count(*) into n from public.hanon_docs where space = sp;
  if n > 20000 then raise exception 'space full'; end if;
  insert into public.hanon_docs(space, kind, id, data, deleted, updated_at)
  select sp, x->>'kind', x->>'id', coalesce(x->'data', '{}'::jsonb), coalesce((x->>'deleted')::boolean, false), now()
  from jsonb_array_elements(docs) x
  on conflict (space, kind, id) do update
    set data = excluded.data, deleted = excluded.deleted, updated_at = now();
  return now();
end $$;
revoke execute on function public.hanon_pull(text, timestamptz) from public;
revoke execute on function public.hanon_push(text, jsonb) from public;
grant execute on function public.hanon_pull(text, timestamptz) to anon, authenticated;
grant execute on function public.hanon_push(text, jsonb) to anon, authenticated;
