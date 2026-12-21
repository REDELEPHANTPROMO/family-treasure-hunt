create table public.family_sessions (
 code text primary key check (code ~ '^[A-F0-9]{12}$'),
 kind text not null check(kind in ('hunt','quiz')),
 host_hash text not null,
 names text[] not null,
 invite text not null,
 round_no integer not null default 1,
 generation integer not null default 1,
 started_at timestamptz,
 players jsonb not null default '{}',
 scores jsonb not null default '{}',
 updated_at timestamptz not null default now()
);
alter table public.family_sessions enable row level security;
revoke all on public.family_sessions from public, anon, authenticated;
grant select,insert,update,delete on public.family_sessions to service_role;
create function public.family_session_action(p jsonb) returns jsonb
language plpgsql security invoker set search_path = '' as $$
declare
 s public.family_sessions%rowtype;
 act text := p->>'action'; c text := upper(p->>'code'); k text := p->>'kind';
 tok text := p->>'token'; h text; side text; i integer; nm text[];
 pl jsonb; scorekey text; pts integer; secs integer; done boolean;
begin
 if c is null or c !~ '^[A-F0-9]{12}$' or tok is null or tok !~ '^[a-f0-9]{64}$' then raise exception 'Invalid session credentials'; end if;
 h := encode(sha256(convert_to(tok,'UTF8')),'hex');
 if act='create' then
  nm := array(select jsonb_array_elements_text(p->'names'));
  if k not in ('hunt','quiz') or cardinality(nm) not between 2 and 10 or exists(select 1 from unnest(nm) n where length(n) not between 1 and 35) or length(p->>'invite') not between 5 and 24000 then raise exception 'Invalid game settings'; end if;
  insert into public.family_sessions(code,kind,host_hash,names,invite) values(c,k,h,nm,p->>'invite');
 end if;
 select * into s from public.family_sessions where code=c for update;
 if not found or s.kind<>k or s.updated_at < now()-interval '30 days' then raise exception 'Game not found or expired'; end if;
 side := (select key from jsonb_each(s.players) where value->>'hash'=h limit 1);
 if act='join' then
  i := (p->>'side')::integer;
  if i not between 1 and cardinality(s.names) then raise exception 'Choose a valid team'; end if;
  if side is not null and side<>i::text then raise exception 'This phone already selected a team'; end if;
  if s.players ? i::text and s.players->i::text->>'hash'<>h then raise exception 'Team already taken'; end if;
  if s.started_at is not null and side is null then raise exception 'Round already started'; end if;
  side:=i::text;
  if not s.players ? side then s.players:=jsonb_set(s.players,array[side],jsonb_build_object('hash',h,'ready',false)); end if;
 elsif act='ready' then
  if side is null then raise exception 'Join a team first'; end if;
  s.players:=jsonb_set(s.players,array[side,'ready'],'true'::jsonb);
 elsif act='start' then
  if h<>s.host_hash then raise exception 'Host only'; end if;
  if (select count(*) from jsonb_each(s.players) where value->>'ready'='true')<>cardinality(s.names) then raise exception 'Wait for all teams to be ready'; end if;
  s.started_at:=coalesce(s.started_at,clock_timestamp());
 elsif act='score' then
  if side is null or s.started_at is null or (p->>'round')::int<>s.round_no or (p->>'generation')::int<>s.generation then raise exception 'Round is no longer active'; end if;
  pts:=(p->>'points')::integer; secs:=(p->>'seconds')::integer; done:=(p->>'done')::boolean;
  if pts not between -100000 and 128 or secs not between 0 and 172800 or done is null then raise exception 'Invalid score'; end if;
  scorekey:=s.round_no::text||':'||side;
  if coalesce((s.scores->scorekey->>'done')::boolean,false)=false then
   s.scores:=jsonb_set(s.scores,array[scorekey],jsonb_build_object('side',side::int,'round',s.round_no,'points',pts,'seconds',secs,'done',done));
  end if;
 elsif act in ('next','reset') then
  if h<>s.host_hash then raise exception 'Host only'; end if;
  if (p->>'round')::int<>s.round_no or (p->>'generation')::int<>s.generation then raise exception 'Round already changed'; end if;
  if act='next' and (select count(*) from jsonb_each(s.scores) where (value->>'round')::int=s.round_no and (value->>'done')::boolean)<>cardinality(s.names) then raise exception 'Wait for all results'; end if;
  if length(p->>'invite') not between 5 and 24000 then raise exception 'Invalid invitation'; end if;
  s.invite:=p->>'invite'; s.started_at:=null;
  if act='reset' then s.round_no:=1; s.scores:='{}'; s.generation:=s.generation+1; else s.round_no:=s.round_no+1; end if;
  select coalesce(jsonb_object_agg(key,value||'{"ready":false}'::jsonb),'{}') into pl from jsonb_each(s.players);
  s.players:=pl;
 elsif act not in ('read','create') then raise exception 'Unknown action';
 end if;
 if act<>'read' then update public.family_sessions set players=s.players,scores=s.scores,invite=s.invite,started_at=s.started_at,round_no=s.round_no,generation=s.generation,updated_at=now() where code=c; end if;
 return jsonb_build_object('code',s.code,'kind',s.kind,'names',s.names,'invite',s.invite,'round',s.round_no,'generation',s.generation,'started',s.started_at,'host',h=s.host_hash,'side',side::int,'scores',s.scores,'players',(select coalesce(jsonb_object_agg(key,value-'hash'),'{}') from jsonb_each(s.players)));
end;
$$;
revoke execute on function public.family_session_action(jsonb) from public,anon,authenticated;
grant execute on function public.family_session_action(jsonb) to service_role;
