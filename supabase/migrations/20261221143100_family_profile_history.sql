create or replace function public.family_session_action(p jsonb) returns jsonb
language plpgsql security invoker set search_path = '' as $$
declare
 s public.family_sessions%rowtype;
 act text := p->>'action'; c text := upper(p->>'code'); k text := p->>'kind';
 tok text := p->>'token'; h text; side text; i integer; nm text[];
 pl jsonb; scorekey text; pts integer; secs integer; done boolean;
 prof public.family_profiles%rowtype; pname text; av text; maxplayers integer; target integer; playerrow record; newplayers jsonb; newnames text[]; hist jsonb;
begin
 if c is null or c !~ '^[A-F0-9]{12}$' or tok is null or tok !~ '^[a-f0-9]{64}$' then raise exception 'Invalid session credentials'; end if;
 h := encode(sha256(convert_to(tok,'UTF8')),'hex');
 if act='profile_save' then
  pname:=trim(p->>'name'); av:=p->>'avatar';
  if pname is null or length(pname) not between 1 and 35 or av is null or not (length(av)<=16 or (length(av)<=25000 and av ~ '^data:image/(jpeg|png|webp);base64,[A-Za-z0-9+/]+={0,2}$')) then raise exception 'Invalid profile name or avatar'; end if;
  insert into public.family_profiles(id_hash,name,avatar) values(h,pname,av)
  on conflict(id_hash) do update set name=excluded.name,avatar=excluded.avatar,updated_at=now();
 end if;
 if act='profile_record' then
  if k not in ('hunt','quiz') or p->>'gameId' is null or length(p->>'gameId') not between 1 and 140 then raise exception 'Invalid game result'; end if;
  select * into prof from public.family_profiles where id_hash=h;
  if not found then raise exception 'Profile not found'; end if;
  pts:=(p->>'points')::int;secs:=(p->>'seconds')::int;
  if pts is null or secs is null or pts not between -100000 and 128 or secs not between 0 and 172800 then raise exception 'Invalid score'; end if;
  insert into public.family_history(profile_hash,code,generation,round_no,kind,player_name,points,seconds)
  values(h,'local:'||encode(sha256(convert_to(p->>'gameId','UTF8')),'hex'),1,1,k,prof.name,pts,secs) on conflict do nothing;
  return jsonb_build_object('saved',true);
 end if;
 if act in ('profile_read','profile_save') then
  select * into prof from public.family_profiles where id_hash=h;
  if not found then raise exception 'Profile not found'; end if;
  select coalesce(jsonb_agg(to_jsonb(t)),'[]') into hist from (select kind,points,seconds,place,played_at,round_no,generation,code,player_name from public.family_history where profile_hash=h order by played_at desc limit 200) t;
  return jsonb_build_object('name',prof.name,'avatar',prof.avatar,'history',hist,'stats',(select jsonb_build_object('played',count(*),'wins',count(*) filter(where place=1),'points',coalesce(sum(points),0),'best',max(points)) from public.family_history where profile_hash=h));
 end if;
 if act='create_lobby' then
  maxplayers:=(p->>'limit')::integer;
  if k not in ('hunt','quiz') or maxplayers not between 2 and (case k when 'hunt' then 4 else 10 end) or length(p->>'invite') not between 5 and 24000 then raise exception 'Invalid lobby settings'; end if;
  select * into prof from public.family_profiles where id_hash=h;
  if not found then raise exception 'Create a profile first'; end if;
  insert into public.family_sessions(code,kind,host_hash,names,invite,lobby_open,lobby_limit) values(c,k,h,'{}',p->>'invite',true,maxplayers);
 end if;
 if act='create' then
  nm := array(select jsonb_array_elements_text(p->'names'));
  if k not in ('hunt','quiz') or cardinality(nm) not between 2 and 10 or exists(select 1 from unnest(nm) n where length(n) not between 1 and 35) or length(p->>'invite') not between 5 and 24000 then raise exception 'Invalid game settings'; end if;
  insert into public.family_sessions(code,kind,host_hash,names,invite) values(c,k,h,nm,p->>'invite');
 end if;
 select * into s from public.family_sessions where code=c for update;
 if not found or s.kind<>k or s.updated_at < now()-interval '30 days' then raise exception 'Game not found or expired'; end if;
 side := (select key from jsonb_each(s.players) where value->>'hash'=h limit 1);
 if act='leaderboard' then
  if side is null and h<>s.host_hash then raise exception 'Join this room first'; end if;
  select coalesce(jsonb_agg(to_jsonb(t) order by t.points desc,t.wins desc,t.name),'[]') into hist from (
   select fp.name,fp.avatar,count(fh.profile_hash) as played,count(*) filter(where fh.place=1) as wins,coalesce(sum(fh.points),0) as points
   from public.family_profiles fp left join public.family_history fh on fh.profile_hash=fp.id_hash
   where fp.id_hash in (select value->>'hash' from jsonb_each(s.players) where (value->>'profile')::boolean)
   group by fp.id_hash,fp.name,fp.avatar
  ) t;
  return jsonb_build_object('leaderboard',hist);
 end if;
 if act='lobby_join' then
  if not s.lobby_open then raise exception 'The host has already closed joining'; end if;
  select * into prof from public.family_profiles where id_hash=h;
  if not found then raise exception 'Create a profile first'; end if;
  if side is null then
   if cardinality(s.names)>=s.lobby_limit then raise exception 'Waiting room is full'; end if;
   if exists(select 1 from unnest(s.names) n where lower(n)=lower(prof.name)) then raise exception 'That name is taken; edit your profile name'; end if;
   s.names:=array_append(s.names,prof.name);side:=cardinality(s.names)::text;
   s.players:=jsonb_set(s.players,array[side],jsonb_build_object('hash',h,'profile',true,'name',prof.name,'avatar',prof.avatar,'ready',false));
  end if;
 elsif act in ('lobby_remove','lobby_leave') then
  if not s.lobby_open then raise exception 'Teams are already locked'; end if;
  if act='lobby_remove' and h<>s.host_hash then raise exception 'Host only'; end if;
  target:=case when act='lobby_remove' then (p->>'side')::int else side::int end;
  if target is null or not s.players ? target::text then raise exception 'Player not found'; end if;
  newplayers:='{}';newnames:='{}';i:=0;
  for playerrow in select key,value from jsonb_each(s.players) where key::int<>target order by key::int loop
   i:=i+1;newnames:=array_append(newnames,playerrow.value->>'name');newplayers:=jsonb_set(newplayers,array[i::text],playerrow.value);
  end loop;
  s.names:=newnames;s.players:=newplayers;side:=(select key from jsonb_each(s.players) where value->>'hash'=h limit 1);
 elsif act='lobby_lock' then
  if h<>s.host_hash then raise exception 'Host only'; end if;
  nm:=array(select jsonb_array_elements_text(p->'names'));
  if not s.lobby_open or cardinality(s.names)<2 or nm<>s.names or length(p->>'invite') not between 5 and 24000 then raise exception 'At least two players must join; check the current roster'; end if;
  s.lobby_open:=false;s.invite:=p->>'invite';
 elsif act='join' then
  if s.lobby_limit is not null then raise exception 'Use your own profile to join this game'; end if;
  i := (p->>'side')::integer;
  if i not between 1 and cardinality(s.names) then raise exception 'Choose a valid team'; end if;
  if side is not null and side<>i::text then raise exception 'This phone already selected a team'; end if;
  if s.players ? i::text and s.players->i::text->>'hash'<>h then raise exception 'Team already taken'; end if;
  if s.started_at is not null and side is null then raise exception 'Round already started'; end if;
  side:=i::text;
  if not s.players ? side then s.players:=jsonb_set(s.players,array[side],jsonb_build_object('hash',h,'ready',false)); end if;
 elsif act='ready' then
  if side is null or s.lobby_open then raise exception 'Join a team and wait for the host to lock the lobby'; end if;
  s.players:=jsonb_set(s.players,array[side,'ready'],'true'::jsonb);
 elsif act='start' then
  if h<>s.host_hash then raise exception 'Host only'; end if;
  if s.lobby_open then raise exception 'Lock the lobby first'; end if;
  if (select count(*) from jsonb_each(s.players) where value->>'ready'='true')<>cardinality(s.names) then raise exception 'Wait for all teams to be ready'; end if;
  s.started_at:=coalesce(s.started_at,clock_timestamp());
 elsif act='score' then
  if side is null or s.started_at is null or (p->>'round')::int<>s.round_no or (p->>'generation')::int<>s.generation then raise exception 'Round is no longer active'; end if;
  pts:=(p->>'points')::integer; secs:=(p->>'seconds')::integer; done:=(p->>'done')::boolean;
  if pts not between -100000 and 128 or secs not between 0 and 172800 or done is null then raise exception 'Invalid score'; end if;
  scorekey:=s.round_no::text||':'||side;
  if coalesce((s.scores->scorekey->>'done')::boolean,false)=false then
   s.scores:=jsonb_set(s.scores,array[scorekey],jsonb_build_object('side',side::int,'round',s.round_no,'points',pts,'seconds',secs,'done',done));
   if done and coalesce((s.players->side->>'profile')::boolean,false) then
    insert into public.family_history(profile_hash,code,generation,round_no,kind,player_name,points,seconds)
    values(h,c,s.generation,s.round_no,k,s.names[side::int],pts,secs)
    on conflict(profile_hash,code,generation,round_no) do nothing;
   end if;
   if (select count(*) from jsonb_each(s.scores) where (value->>'round')::int=s.round_no and (value->>'done')::boolean)=cardinality(s.names) then
    update public.family_history fh set place=ranked.place from (
     select (value->>'side')::int as pos,rank() over(order by (value->>'points')::int desc,(value->>'seconds')::int asc)::int as place from jsonb_each(s.scores) where (value->>'round')::int=s.round_no and (value->>'done')::boolean
    ) ranked where fh.code=c and fh.generation=s.generation and fh.round_no=s.round_no and fh.profile_hash=s.players->ranked.pos::text->>'hash';
   end if;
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
 elsif act not in ('read','create','create_lobby') then raise exception 'Unknown action';
 end if;
 if act<>'read' then update public.family_sessions set names=s.names,lobby_open=s.lobby_open,players=s.players,scores=s.scores,invite=s.invite,started_at=s.started_at,round_no=s.round_no,generation=s.generation,updated_at=now() where code=c; end if;
 return jsonb_build_object('code',s.code,'open',s.lobby_open,'limit',s.lobby_limit,'kind',s.kind,'names',s.names,'invite',s.invite,'round',s.round_no,'generation',s.generation,'started',s.started_at,'host',h=s.host_hash,'side',side::int,'scores',s.scores,'players',(select coalesce(jsonb_object_agg(key,(case when p->'known_names'=to_jsonb(s.names) then value-'hash'-'avatar' else value-'hash' end)),'{}') from jsonb_each(s.players)));
end;
$$;
revoke execute on function public.family_session_action(jsonb) from public,anon,authenticated;
grant execute on function public.family_session_action(jsonb) to service_role;
