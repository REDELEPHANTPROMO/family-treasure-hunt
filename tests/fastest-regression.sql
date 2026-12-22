-- Run only on family-games. All rows rolled back.
begin;
set local role service_role;
do $$
declare c text:=upper(substr(replace(gen_random_uuid()::text,'-',''),1,12));
 a jsonb:=jsonb_build_object('kind','speed','code',c,'token',replace(gen_random_uuid()::text||gen_random_uuid()::text,'-',''));
 b jsonb:=jsonb_build_object('kind','speed','code',c,'token',replace(gen_random_uuid()::text||gen_random_uuid()::text,'-',''));
 cfg text:='{"variant":"fast","category":"Mixed","difficulty":"mixed","length":2,"seconds":30}'; v jsonb; answer text; qid text; stamp jsonb:='{"round":1,"generation":1,"idx":0}';
begin
 perform public.family_session_action(a||'{"action":"profile_save","name":"Fast test 1","avatar":"AV3:000000000000"}');
 perform public.family_session_action(b||'{"action":"profile_save","name":"Fast test 2","avatar":"AV3:000000000000"}');
 perform public.family_session_action(a||jsonb_build_object('action','create_lobby','invite',cfg,'limit',2));
 perform public.family_session_action(a||'{"action":"lobby_join"}');
 v:=public.family_session_action(b||'{"action":"lobby_join"}');
 perform public.family_session_action(a||jsonb_build_object('action','lobby_lock','invite',cfg,'names',v->'names'));
 perform public.family_session_action(a||'{"action":"ready"}');
 perform public.family_session_action(b||'{"action":"ready"}');
 perform public.family_session_action(a||'{"action":"start"}');
 v:=public.family_session_action(b||'{"action":"read"}');
 if v->'speed'->>'phase'<>'idle' then raise exception 'Fast mode must remain manually hosted';end if;
 perform public.family_session_action(a||'{"action":"speed_open"}');
 update public.family_sessions set speed=speed||jsonb_build_object('opened',clock_timestamp()-interval '1 second','deadline',clock_timestamp()+interval '30 seconds') where code=c;
 select speed->'deck'->>0 into qid from public.family_sessions where code=c;
 select q.answer into answer from public.family_speed_questions q where q.id=qid;
 perform public.family_session_action(a||stamp||jsonb_build_object('action','speed_answer','choice',answer));
 v:=public.family_session_action(b||'{"action":"read"}');
 if v->'speed'->>'phase'<>'open' then raise exception 'Fast question closed too early';end if;
 perform public.family_session_action(b||stamp||jsonb_build_object('action','speed_answer','choice',answer));
 v:=public.family_session_action(b||'{"action":"read"}');
 if v->'speed'->>'phase'<>'closed' or (v->'scores'->'1:1'->>'points')::int<>4 or (v->'scores'->'1:2'->>'points')::int<>3 then raise exception 'Fast scoring changed';end if;
end $$;
select 'PASS: Fastest Finger First still manually hosted and awards ranked points to multiple correct players' result;
rollback;
