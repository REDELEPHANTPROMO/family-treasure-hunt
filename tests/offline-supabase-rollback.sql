-- Run only in the family-games database. No schema changes or permanent test data.
begin;
set local role service_role;
do $$
declare tok text:=replace(gen_random_uuid()::text||gen_random_uuid()::text,'-',''); c text:=upper(substr(replace(gen_random_uuid()::text,'-',''),1,12)); base jsonb; a jsonb; b jsonb; h jsonb;
begin
base:=jsonb_build_object('kind','quiz','token',tok,'code','000000000000');
perform public.family_session_action(base||'{"action":"profile_save","name":"offline rollback test","avatar":"🙂"}');
perform public.family_session_action(base||'{"action":"question_mark","id":"Sport-0","category":"Mixed","difficulty":"mixed","event":"offline-event-1"}');
a:=public.family_session_action(base||'{"action":"questions_seen"}');
perform public.family_session_action(base||'{"action":"question_mark","id":"Sport-0","category":"Mixed","difficulty":"mixed","event":"offline-event-1"}');
b:=public.family_session_action(base||'{"action":"questions_seen"}');
if a->'dates'<>b->'dates' or not(b->'seen' ? 'Sport-0') then raise exception 'Question retry changed timestamp or lost history';end if;
perform public.family_session_action(base||'{"action":"profile_record","gameId":"offline-game-1","points":2,"seconds":12}');
perform public.family_session_action(base||'{"action":"profile_record","gameId":"offline-game-1","points":2,"seconds":12}');
h:=public.family_session_action(base||'{"action":"profile_read"}');
if jsonb_array_length(h->'history')<>1 then raise exception 'Duplicate score';end if;
a:=public.family_session_action(base||jsonb_build_object('action','create_lobby','code',c,'limit',2,'invite','QUIZ1.test'));
if not coalesce((a->>'open')::boolean,false) then raise exception 'Online lobby failed';end if;
end $$;
select 'PASS: deployed question replay, score deduplication, online lobby creation (all rolled back)' result;
rollback;
