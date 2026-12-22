-- Existing family-games Supabase project; no persistent test records.
begin;
set local role service_role;
do $$
declare
 c text:=upper(substr(replace(gen_random_uuid()::text,'-',''),1,12));
 t1 text:=replace(gen_random_uuid()::text||gen_random_uuid()::text,'-','');
 t2 text:=replace(gen_random_uuid()::text||gen_random_uuid()::text,'-','');
 a jsonb:=jsonb_build_object('kind','speed','code',c,'token',t1);
 b jsonb:=jsonb_build_object('kind','speed','code',c,'token',t2);
 cfg text:='{"variant":"buzzer","category":"Mixed","difficulty":"mixed","length":2,"seconds":30,"bingoGoal":"line"}';
 v jsonb; stamp jsonb:='{"round":1,"generation":1,"idx":0}'; qid text; right_answer text; wrong_answer text; rejected boolean;
begin
 perform public.family_session_action(a||'{"action":"profile_save","name":"Avatar test A","avatar":"AV3:123012120153"}');
 perform public.family_session_action(b||'{"action":"profile_save","name":"Avatar test B","avatar":"AV3:010001000000"}');
 perform public.family_session_action(a||jsonb_build_object('action','create_lobby','invite',cfg,'limit',2));
 perform public.family_session_action(a||'{"action":"lobby_join"}');
 v:=public.family_session_action(b||'{"action":"lobby_join"}');
 if v->'players'->'1'->>'avatar'<>'AV3:123012120153' then raise exception 'Avatar did not cross devices'; end if;
 perform public.family_session_action(a||jsonb_build_object('action','lobby_lock','invite',cfg,'names',v->'names'));
 perform public.family_session_action(a||'{"action":"ready"}');
 perform public.family_session_action(b||'{"action":"ready"}');
 perform public.family_session_action(a||'{"action":"start"}');
 perform public.family_session_action(a||'{"action":"speed_open"}');
 -- Adjust clock only for this isolated test row to avoid waiting for countdown.
 update public.family_sessions set speed=speed||jsonb_build_object('opened',clock_timestamp()-interval '1 second','deadline',clock_timestamp()+interval '30 seconds') where code=c;
 select speed->'deck'->>0 into qid from public.family_sessions where code=c;
 select answer into right_answer from public.family_speed_questions where id=qid;
 v:=public.family_session_action(a||stamp||'{"action":"speed_buzz"}');
 if v->'speed'->>'turn'<>'1' then raise exception 'First buzzer not accepted'; end if;
 rejected:=false;
 begin perform public.family_session_action(b||stamp||'{"action":"speed_buzz"}'); exception when others then rejected:=true; end;
 if not rejected then raise exception 'Second buzzer incorrectly accepted'; end if;
 select value into wrong_answer from jsonb_array_elements_text(v->'speed'->'options') where value<>right_answer limit 1;
 v:=public.family_session_action(a||stamp||jsonb_build_object('action','speed_answer','choice',wrong_answer));
 if v->'speed'->>'turn' is not null or (v->'scores'->'1:1'->>'points')::int<>-1 then raise exception 'Wrong answer did not release turn/score'; end if;
 rejected:=false;
 begin perform public.family_session_action(a||stamp||'{"action":"speed_buzz"}'); exception when others then rejected:=true; end;
 if not rejected then raise exception 'Wrong player could buzz again'; end if;
 v:=public.family_session_action(b||stamp||'{"action":"speed_buzz"}');
 if v->'speed'->>'turn'<>'2' then raise exception 'Other player could not buzz'; end if;
 v:=public.family_session_action(b||stamp||jsonb_build_object('action','speed_answer','choice',right_answer));
 if (v->'scores'->'1:2'->>'points')::int<>4 then raise exception 'Correct score not awarded'; end if;
 v:=public.family_session_action(a||'{"action":"read"}');
 if v->'speed'->>'phase'<>'closed' then raise exception 'Question not closed'; end if;
 perform public.family_session_action(a||'{"action":"speed_open"}');
 if (select speed->'deck'->>1 from public.family_sessions where code=c)=qid then raise exception 'Repeated question'; end if;
 v:=public.family_session_action(a||'{"action":"questions_seen"}');
 if jsonb_array_length(v->'seen')<2 then raise exception 'Question history not recorded'; end if;
end $$;
select 'PASS: avatar sharing, server lock, exclusive buzzer, wrong answer exclusion, scores, next question and history' as result;
rollback;
