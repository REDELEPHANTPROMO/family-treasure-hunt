-- Isolated Photo Hunt data. No changes to any existing family game tables.
begin;
create table if not exists public.photo_hunt_rooms (
 code text primary key check (code ~ '^[0-9A-F]{10}$'),
 revision integer not null default 0 check (revision >= 0),
 expires_at timestamptz not null default (now() + interval '24 hours'),
 state jsonb not null check (jsonb_typeof(state) = 'object' and octet_length(state::text) <= 150000)
);
create index if not exists photo_hunt_expiry_idx on public.photo_hunt_rooms(expires_at);
create table if not exists public.photo_hunt_images (
 room_code text not null references public.photo_hunt_rooms(code) on delete cascade,
 id uuid not null,
 data text not null check (length(data) <= 95000 and data like 'data:image/jpeg;base64,%'),
 primary key(room_code,id)
);
-- Bounded storage, including simultaneous creates and abandoned uploads.
create or replace function public.photo_hunt_room_limit() returns trigger
language plpgsql security invoker set search_path = '' as $$
begin
 perform pg_catalog.pg_advisory_xact_lock(73829101::bigint);
 if (select count(*) from public.photo_hunt_rooms where expires_at > pg_catalog.now()) >= 20 then
  raise exception 'Photo Hunt room limit reached';
 end if;
 return new;
end $$;
create or replace function public.photo_hunt_image_limit() returns trigger
language plpgsql security invoker set search_path = '' as $$
begin
 perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtext(new.room_code)::bigint);
 if (select count(*) from public.photo_hunt_images where room_code = new.room_code) >= 60 then
  raise exception 'Photo Hunt image limit reached';
 end if;
 return new;
end $$;
revoke all on function public.photo_hunt_room_limit(),public.photo_hunt_image_limit() from public,anon,authenticated;
grant execute on function public.photo_hunt_room_limit(),public.photo_hunt_image_limit() to service_role;
drop trigger if exists photo_hunt_room_limit on public.photo_hunt_rooms;
create trigger photo_hunt_room_limit before insert on public.photo_hunt_rooms for each row execute function public.photo_hunt_room_limit();
drop trigger if exists photo_hunt_image_limit on public.photo_hunt_images;
create trigger photo_hunt_image_limit before insert on public.photo_hunt_images for each row execute function public.photo_hunt_image_limit();
alter table public.photo_hunt_rooms enable row level security;
alter table public.photo_hunt_images enable row level security;
revoke all on public.photo_hunt_rooms,public.photo_hunt_images from public,anon,authenticated;
grant select,insert,update,delete on public.photo_hunt_rooms,public.photo_hunt_images to service_role;
commit;
