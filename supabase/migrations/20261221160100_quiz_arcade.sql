alter table public.family_history drop constraint family_history_kind_check;
alter table public.family_history add constraint family_history_kind_check check(kind in ('hunt','quiz','speed','gamble','survival','bingo'));
create function public.family_bingo_won(board jsonb,marked jsonb,goal text) returns boolean
language sql immutable security invoker set search_path='' as $$
select case when board is null or jsonb_array_length(board)<>9 then false when goal='full' then marked @> board else exists(select 1 from (values(0,1,2),(3,4,5),(6,7,8),(0,3,6),(1,4,7),(2,5,8),(0,4,8),(2,4,6)) as l(a,b,c) where marked @> jsonb_build_array(board->l.a,board->l.b,board->l.c)) end
$$;
revoke execute on function public.family_bingo_won(jsonb,jsonb,text) from public,anon,authenticated;
grant execute on function public.family_bingo_won(jsonb,jsonb,text) to service_role;
create or replace function public.family_speed_deck(settings text,hashes text[]) returns jsonb
language plpgsql security invoker set search_path='' as $$
declare cfg jsonb:=settings::jsonb; n int; duration int; deck jsonb; counts jsonb;
begin
 n:=(cfg->>'length')::int;duration:=(cfg->>'seconds')::int;
 if n is null or n not between 2 and 20 or duration is null or duration not in (5,10,15,20,30,45,60) or coalesce(cfg->>'variant','') not in ('fast','buzzer','gamble','survival','bingo') or coalesce(cfg->>'difficulty','') not in ('mixed','easy','medium','hard') or coalesce(cfg->>'category','')='' then raise exception 'Invalid speed quiz settings'; end if;
 if cfg->>'variant'='bingo' and (n<9 or coalesce(cfg->>'bingoGoal','line') not in ('line','full')) then raise exception 'Bingo needs at least nine questions';end if;
 counts:=public.family_question_counts(hashes,cfg->>'category',cfg->>'difficulty',true);
 select coalesce(jsonb_agg(id order by hits,rnd),'[]') into deck from (select q.id,coalesce((counts->>q.id)::int,0) hits,random() rnd from public.family_speed_questions q join public.family_question_catalog b on b.id=q.id where (cfg->>'category'='Mixed' or q.category=cfg->>'category') and (cfg->>'difficulty'='mixed' or q.level=cfg->>'difficulty') order by hits,rnd limit n) q;
 if jsonb_array_length(deck)<n then raise exception 'Not enough multiple-choice questions for these settings. Choose Mixed or fewer questions.'; end if;
 return jsonb_build_object('deck',deck,'idx',-1,'phase','idle','answers','{}'::jsonb,'turn',null,'turn_until',null);
end;$$;
revoke execute on function public.family_speed_deck(text,text[]) from public,anon,authenticated;
grant execute on function public.family_speed_deck(text,text[]) to service_role;
create or replace function public.family_speed_new(settings text) returns jsonb language sql security invoker set search_path='' as $$ select public.family_speed_deck(settings,'{}'::text[]) $$;
create or replace function public.family_session_action(p jsonb) returns jsonb
language plpgsql security invoker set search_path = '' as $$
declare
 s public.family_sessions%rowtype;
 act text := p->>'action'; c text := upper(p->>'code'); k text := p->>'kind';
 tok text := p->>'token'; h text; side text; i integer; nm text[];
 pl jsonb; scorekey text; pts integer; secs integer; done boolean;
 prof public.family_profiles%rowtype; pname text; av text; maxplayers integer; target integer; playerrow record; newplayers jsonb; newnames text[]; hist jsonb;
 sp jsonb; cfg jsonb; q public.family_speed_questions%rowtype; moment timestamptz; opened timestamptz; deadline timestamptz; turnside text;
 ans jsonb; correct boolean; place_no int; choice text; delta_seconds int; scoreold jsonb; options_json jsonb; speed_changed boolean:=false; sp_public jsonb; variant text; lives jsonb; bets jsonb; cards jsonb; marks jsonb; board jsonb; marked jsonb; stake int; balance int; active_count int; winner_count int; won boolean; stop_round boolean;
begin
 if c is null or c !~ '^[A-F0-9]{12}$' or tok is null or tok !~ '^[a-f0-9]{64}$' then raise exception 'Invalid session credentials'; end if;
 h := encode(sha256(convert_to(tok,'UTF8')),'hex');
 if act in ('questions_seen','question_mark') then
  if not exists(select 1 from public.family_profiles where id_hash=h) then raise exception 'Profile not found';end if;
  if act='question_mark' then
   if not exists(select 1 from public.family_question_catalog where id=p->>'id') then raise exception 'Unknown question';end if;
   if p ? 'reset' then
    if jsonb_typeof(p->'reset')<>'array' or jsonb_array_length(p->'reset')>1200 then raise exception 'Invalid question reset';end if;
    delete from public.family_question_seen z where z.profile_hash=h and z.question_id in (select jsonb_array_elements_text(p->'reset'));
   end if;
   insert into public.family_question_seen(profile_hash,question_id) values(h,p->>'id') on conflict do nothing;
   return jsonb_build_object('saved',true);
  end if;
  return jsonb_build_object('seen',(select coalesce(jsonb_agg(question_id),'[]') from public.family_question_seen where profile_hash=h));
 end if;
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
  if k not in ('hunt','quiz','speed') or maxplayers not between 2 and (case when k in ('hunt','speed') then 4 else 10 end) or length(p->>'invite') not between 5 and 24000 then raise exception 'Invalid lobby settings'; end if;
  if k='speed' then perform public.family_speed_new(p->>'invite'); end if;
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
 moment:=clock_timestamp();
 if k='speed' then cfg:=s.invite::jsonb;variant:=cfg->>'variant';end if;
 -- Betting phase opens before the question is revealed.
 if k='speed' and s.speed->>'phase'='betting' then
  sp:=s.speed;bets:=sp->'bets';
  if moment>=(sp->>'bet_deadline')::timestamptz or (select count(*) from jsonb_each(bets))=cardinality(s.names) then
   for i in 1..cardinality(s.names) loop
    if not bets ? i::text then bets:=jsonb_set(bets,array[i::text],'0'::jsonb);end if;
   end loop;
   opened:=moment+interval '4 seconds';deadline:=opened+make_interval(secs=>(cfg->>'seconds')::int);
   s.speed:=sp||jsonb_build_object('phase','open','opened',opened,'deadline',deadline,'bets',bets);
   speed_changed:=true;
  end if;
 end if;
 -- Finalise timed questions and expired buzzer turns before processing the next request.
 if k='speed' and s.speed is not null and s.speed->>'phase'='open' then
  sp:=s.speed;ans:=sp->'answers';deadline:=(sp->>'deadline')::timestamptz;turnside:=sp->>'turn';
  if turnside is not null and (sp->>'turn_until')::timestamptz<=moment then
   ans:=jsonb_set(ans,array[turnside],jsonb_build_object('correct',false,'points',0,'timeout',true));
   sp:=sp||jsonb_build_object('answers',ans,'turn',null,'turn_until',null);speed_changed:=true;
  end if;
  if moment>=deadline or (select count(*) from jsonb_each(ans))=cardinality(s.names) then
   lives:=coalesce(sp->'lives','{}');marks:=coalesce(sp->'marks','{}');cards:=coalesce(sp->'cards','{}');bets:=coalesce(sp->'bets','{}');
   stop_round:=false;active_count:=0;winner_count:=0;
   for i in 1..cardinality(s.names) loop
    scorekey:=s.round_no::text||':'||i::text;scoreold:=coalesce(s.scores->scorekey,jsonb_build_object('side',i,'round',s.round_no,'points',0,'seconds',0,'done',false));
    if not ans ? i::text then
     pts:=case when variant='gamble' then -coalesce((bets->>i::text)::int,0) else 0 end;
     ans:=jsonb_set(ans,array[i::text],jsonb_build_object('correct',false,'points',pts,'timeout',true));
     if pts<>0 then s.scores:=jsonb_set(s.scores,array[scorekey],scoreold||jsonb_build_object('points',(scoreold->>'points')::int+pts));end if;
    end if;
    if variant='survival' then
     target:=coalesce((lives->>i::text)::int,3);
     if target>0 and not coalesce((ans->i::text->>'correct')::boolean,false) then target:=target-1;end if;
     lives:=jsonb_set(lives,array[i::text],to_jsonb(target));if target>0 then active_count:=active_count+1;end if;
    elsif variant='bingo' then
     board:=cards->i::text;marked:=coalesce(marks->i::text,'[]');
     won:=public.family_bingo_won(board,marked,coalesce(cfg->>'bingoGoal','line'));
     if won then
      winner_count:=winner_count+1;
      s.scores:=jsonb_set(s.scores,array[scorekey],scoreold||jsonb_build_object('points',(scoreold->>'points')::int+10));
     end if;
    end if;
   end loop;
   if variant='survival' and active_count<=1 then stop_round:=true;end if;
   if variant='bingo' and winner_count>0 then stop_round:=true;end if;
   sp:=sp||jsonb_build_object('lives',lives,'marks',marks,'answers',ans,'phase',case when stop_round or (sp->>'idx')::int+1=jsonb_array_length(sp->'deck') then 'finished' else 'closed' end,'turn',null,'turn_until',null);speed_changed:=true;
   if sp->>'phase'='finished' then
    for i in 1..cardinality(s.names) loop
     scorekey:=s.round_no::text||':'||i::text;scoreold:=coalesce(s.scores->scorekey,jsonb_build_object('side',i,'round',s.round_no,'points',0,'seconds',0));
     s.scores:=jsonb_set(s.scores,array[scorekey],scoreold||'{"done":true}'::jsonb);
     insert into public.family_history(profile_hash,code,generation,round_no,kind,player_name,points,seconds)
     values(s.players->i::text->>'hash',c,s.generation,s.round_no,case when variant in ('gamble','survival','bingo') then variant else k end,s.names[i],(scoreold->>'points')::int,(scoreold->>'seconds')::int) on conflict do nothing;
    end loop;
    update public.family_history fh set place=ranked.place from (select (value->>'side')::int pos,rank() over(order by (value->>'points')::int desc,(value->>'seconds')::int asc)::int place from jsonb_each(s.scores) where (value->>'round')::int=s.round_no) ranked
    where fh.code=c and fh.generation=s.generation and fh.round_no=s.round_no and fh.profile_hash=s.players->ranked.pos::text->>'hash';
   end if;
  end if;
  s.speed:=sp;
 end if;
 if act='question_group' then
  if h<>s.host_hash then raise exception 'Host only';end if;
  return jsonb_build_object('counts',public.family_question_counts(array(select value->>'hash' from jsonb_each(s.players)),p->>'category',p->>'difficulty',false));
 end if;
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
  s.lobby_open:=false;s.invite:=p->>'invite';if k='speed' then s.speed:=public.family_speed_deck(s.invite,array(select value->>'hash' from jsonb_each(s.players)));end if;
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
  if k='speed' and s.started_at is null and variant in ('gamble','survival','bingo') then
   sp:=s.speed;lives:='{}';cards:='{}';marks:='{}';
   for i in 1..cardinality(s.names) loop
    if variant='gamble' then
     scorekey:=s.round_no::text||':'||i::text;s.scores:=jsonb_set(s.scores,array[scorekey],jsonb_build_object('side',i,'round',s.round_no,'points',100,'seconds',0,'done',false));
    elsif variant='survival' then lives:=jsonb_set(lives,array[i::text],'3'::jsonb);
    elsif variant='bingo' then
     select jsonb_agg(n order by rnd) into board from (select n,random() rnd from generate_series(0,jsonb_array_length(sp->'deck')-1) n order by rnd limit 9) a;
     cards:=jsonb_set(cards,array[i::text],board);marks:=jsonb_set(marks,array[i::text],'[]');
    end if;
   end loop;
   s.speed:=sp||jsonb_build_object('lives',lives,'cards',cards,'marks',marks);
  end if;
  s.started_at:=coalesce(s.started_at,clock_timestamp());
 elsif act='speed_open' then
  if k<>'speed' or h<>s.host_hash or s.started_at is null or s.speed->>'phase' not in ('idle','closed') then raise exception 'Only the host may open the next question'; end if;
  sp:=s.speed;i:=(sp->>'idx')::int+1;cfg:=s.invite::jsonb;
  select * into q from public.family_speed_questions where id=sp->'deck'->>i;
  if not found then raise exception 'No more questions';end if;
  perform public.family_question_counts(array(select value->>'hash' from jsonb_each(s.players)),cfg->>'category',cfg->>'difficulty',true);
  insert into public.family_question_seen(profile_hash,question_id) select value->>'hash',q.id from jsonb_each(s.players) where (value->>'profile')::boolean on conflict do nothing;
  select jsonb_agg(value order by random()) into options_json from jsonb_array_elements(q.options);
  opened:=clock_timestamp()+interval '4 seconds';deadline:=opened+make_interval(secs=>(cfg->>'seconds')::int);
  ans:='{}';bets:='{}';
  if variant='survival' then 
   for target in 1..cardinality(s.names) loop if coalesce((sp->'lives'->>target::text)::int,3)=0 then ans:=jsonb_set(ans,array[target::text],jsonb_build_object('correct',false,'points',0,'eliminated',true));end if;end loop;
  elsif variant='gamble' then
   for target in 1..cardinality(s.names) loop
    scorekey:=s.round_no::text||':'||target::text;
    if coalesce((s.scores->scorekey->>'points')::int,0)<=0 then bets:=jsonb_set(bets,array[target::text],'0'::jsonb);end if;
   end loop;
  end if;
  s.speed:=sp||jsonb_build_object('idx',i,'phase',case when variant='gamble' then 'betting' else 'open' end,'bet_deadline',moment+interval '15 seconds','opened',opened,'deadline',deadline,'options',options_json,'answers',ans,'bets',bets,'turn',null,'turn_until',null);
 elsif act='speed_bet' then
  if k<>'speed' or variant<>'gamble' or side is null or s.speed->>'phase'<>'betting' or (p->>'idx')::int is distinct from (s.speed->>'idx')::int or (p->>'round')::int is distinct from s.round_no or (p->>'generation')::int is distinct from s.generation then raise exception 'Betting is closed';end if;
  bets:=s.speed->'bets';if bets ? side then raise exception 'Bet already placed';end if;
  scorekey:=s.round_no::text||':'||side;balance:=coalesce((s.scores->scorekey->>'points')::int,0);stake:=(p->>'stake')::int;
  if stake is null or stake<0 or stake>balance or (stake not in (0,5,10,20,50) and stake<>balance) then raise exception 'Choose a valid stake';end if;
  s.speed:=s.speed||jsonb_build_object('bets',jsonb_set(bets,array[side],to_jsonb(stake)));
 elsif act in ('speed_buzz','speed_answer') then
  if k<>'speed' or side is null or s.started_at is null or s.speed->>'phase'<>'open' then raise exception 'Question is no longer open';end if;
  if (p->>'round')::int is distinct from s.round_no or (p->>'generation')::int is distinct from s.generation or (p->>'idx')::int is distinct from (s.speed->>'idx')::int then raise exception 'Question changed';end if;
  sp:=s.speed;cfg:=s.invite::jsonb;ans:=sp->'answers';opened:=(sp->>'opened')::timestamptz;deadline:=(sp->>'deadline')::timestamptz;
  if moment<opened or moment>=deadline or ans ? side then raise exception 'Wait for the question or you have already answered';end if;
  turnside:=sp->>'turn';
  if act='speed_buzz' then
   if cfg->>'variant'<>'buzzer' or turnside is not null then raise exception 'Another player has the buzzer';end if;
   s.speed:=sp||jsonb_build_object('turn',side,'turn_until',least(deadline,moment+interval '5 seconds'));
  else
   if cfg->>'variant'='buzzer' and turnside is distinct from side then raise exception 'Buzz in first';end if;
   choice:=p->>'choice';if choice is null or not (sp->'options' ? choice) then raise exception 'Choose an answer';end if;
   select * into q from public.family_speed_questions where id=sp->'deck'->>(sp->>'idx')::int;
   correct:=choice=q.answer;place_no:=1+(select count(*) from jsonb_each(ans) where value->>'correct'='true');pts:=case when correct then greatest(1,5-place_no) else -1 end;
   if variant='gamble' then
    stake:=coalesce((sp->'bets'->>side)::int,0);pts:=case when correct then stake else -stake end;
   elsif variant='survival' then pts:=case when correct then 1 else 0 end;
   elsif variant='bingo' then
    board:=sp->'cards'->side;marked:=coalesce(sp->'marks'->side,'[]');pts:=0;
    if correct and board @> jsonb_build_array((sp->>'idx')::int) and not marked @> jsonb_build_array((sp->>'idx')::int) then
     pts:=1;marked:=marked||jsonb_build_array((sp->>'idx')::int);sp:=jsonb_set(sp,array['marks',side],marked);
    end if;
   end if;
   delta_seconds:=greatest(0,ceil(extract(epoch from moment-opened))::int);
   ans:=jsonb_set(ans,array[side],jsonb_build_object('choice',choice,'correct',correct,'points',pts,'place',case when correct then place_no else null end));
   s.speed:=sp||jsonb_build_object('answers',ans,'turn',null,'turn_until',null);
   scorekey:=s.round_no::text||':'||side;scoreold:=coalesce(s.scores->scorekey,jsonb_build_object('side',side::int,'round',s.round_no,'points',0,'seconds',0,'done',false));
   s.scores:=jsonb_set(s.scores,array[scorekey],scoreold||jsonb_build_object('points',(scoreold->>'points')::int+pts,'seconds',(scoreold->>'seconds')::int+delta_seconds));
  end if;
 elsif act='score' then
  if k='speed' then raise exception 'Speed quiz scores are calculated on the server';end if;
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
  s.invite:=p->>'invite'; s.started_at:=null;if k='speed' then s.speed:=public.family_speed_deck(s.invite,array(select value->>'hash' from jsonb_each(s.players)));end if;
  if act='reset' then s.round_no:=1; s.scores:='{}'; s.generation:=s.generation+1; else s.round_no:=s.round_no+1; end if;
  select coalesce(jsonb_object_agg(key,value||'{"ready":false}'::jsonb),'{}') into pl from jsonb_each(s.players);
  s.players:=pl;
 elsif act not in ('read','create','create_lobby') then raise exception 'Unknown action';
 end if;
 if act<>'read' or speed_changed then update public.family_sessions set speed=s.speed, names=s.names,lobby_open=s.lobby_open,players=s.players,scores=s.scores,invite=s.invite,started_at=s.started_at,round_no=s.round_no,generation=s.generation,updated_at=now() where code=c; end if;
 if k='speed' and s.speed is not null then
  sp:=s.speed;sp_public:=sp-'deck'-'answers'-'cards'-'marks'-'bets';sp_public:=sp_public||jsonb_build_object('board',sp->'cards'->side,'marked',sp->'marks'->side,'my_bet',sp->'bets'->side,'bets_placed',(select count(*) from jsonb_each(coalesce(sp->'bets','{}'))));sp_public:=sp_public||jsonb_build_object('total',jsonb_array_length(sp->'deck'),'responded',(select coalesce(jsonb_agg(key),'[]') from jsonb_each(sp->'answers')),'mine',sp->'answers'->side,'server_now',clock_timestamp());
  if sp->>'phase'='betting' or (sp->>'phase'='open' and clock_timestamp()<(sp->>'opened')::timestamptz) then
   sp_public:=sp_public-'options';
  elsif (sp->>'idx')::int>=0 then
   select * into q from public.family_speed_questions where id=sp->'deck'->>(sp->>'idx')::int;
   sp_public:=sp_public||jsonb_build_object('prompt',q.prompt,'category',q.category,'level',q.level);
   if sp->>'phase' in ('closed','finished') then sp_public:=sp_public||jsonb_build_object('correct_answer',q.answer,'results',sp->'answers');end if;
  end if;
 end if;
 return jsonb_build_object('speed',sp_public,'code',s.code,'open',s.lobby_open,'limit',s.lobby_limit,'kind',s.kind,'names',s.names,'invite',s.invite,'round',s.round_no,'generation',s.generation,'started',s.started_at,'host',h=s.host_hash,'side',side::int,'scores',s.scores,'players',(select coalesce(jsonb_object_agg(key,(case when p->'known_names'=to_jsonb(s.names) then value-'hash'-'avatar' else value-'hash' end)),'{}') from jsonb_each(s.players)));
end;
$$;
revoke execute on function public.family_session_action(jsonb) from public,anon,authenticated;
grant execute on function public.family_session_action(jsonb) to service_role;
