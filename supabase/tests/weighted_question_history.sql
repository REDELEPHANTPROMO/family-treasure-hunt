begin;
set local role service_role;
do $$
declare t text:=repeat('a',63)||'1'; u text:=repeat('a',63)||'2'; h text:=encode(sha256(convert_to(t,'UTF8')),'hex'); h2 text:=encode(sha256(convert_to(u,'UTF8')),'hex'); a jsonb; b jsonb; rec public.family_question_catalog%rowtype; prev public.family_question_catalog%rowtype; r int; i int; mathn int; gk int; qid text; cfg text:='{"variant":"fast","category":"Mixed","difficulty":"mixed","length":12,"seconds":20}'; seen text[]:='{}'; n int; before_n int;
begin
 perform public.family_session_action(jsonb_build_object('action','profile_save','code','000000000000','kind','quiz','token',t,'name','weighted test A','avatar','🙂'));
 perform public.family_session_action(jsonb_build_object('action','profile_save','code','000000000000','kind','quiz','token',u,'name','weighted test B','avatar','🙂'));
 perform public.family_question_record(h,'p96','Mixed','mixed',false,'alias-test');
 a:=public.family_question_profile(h);
 if not(a->'seen' ? 'Sport-0') then raise exception 'Alias ID not canonical';end if;
 perform public.family_question_record(h,'Sport-0','Mixed','mixed',false,'alias-test');
 insert into public.family_question_seen(profile_hash,question_id,seen_at) select h,id,clock_timestamp()-interval '1 second' from public.family_question_catalog where category='Science' and active on conflict do nothing;
 select count(*) into before_n from public.family_question_seen where profile_hash=h;
 a:=public.family_question_counts(array[h],'Science','mixed',false);
 if a<>'{}'::jsonb then raise exception 'Science pool did not recycle';end if;
 if (select count(*) from public.family_question_seen where profile_hash=h)<>before_n then raise exception 'Recycling destroyed history';end if;
 a:=public.family_question_counts(array[h],'Mixed','mixed',false);
 if not(a ? 'Sport-0') or not(a ? 'Science-0') then raise exception 'Mixed history lost';end if;
 a:=public.family_question_group(array[h,h2],'Mixed','mixed');
 if not(a->'counts' ? 'Sport-0') or jsonb_array_length(a->'players')<>2 then raise exception 'Group history failed';end if;
 for r in 1..10 loop
  a:=public.family_speed_deck(cfg,array[h2]);
  if jsonb_array_length(a->'deck')<>12 then raise exception 'Bad length';end if;
  mathn:=0;gk:=0;
  for i in 0..11 loop
   qid:=a->'deck'->>i;
   if qid=any(seen) then raise exception 'Repeated before exhaustion %',qid;end if;
   select * into rec from public.family_question_catalog where id=qid;
   if rec.maths then mathn:=mathn+1;end if;if rec.bucket='General knowledge' then gk:=gk+1;end if;
   if prev.id is not null and (prev.category=rec.category or prev.subject=rec.subject or (prev.maths and rec.maths)) then raise exception 'Adjacent category/subject at round % position %: % %',r,i,prev.id,rec.id;end if;
   perform public.family_question_record(h2,qid,'Mixed','mixed',true,'round:'||r||':'||i);
   seen:=array_append(seen,qid);prev:=rec;
  end loop;
  if mathn>1 or gk<4 then raise exception 'Invalid weighted round %: maths %, GK %',r,mathn,gk;end if;
 end loop;
 -- Force all but two multiple-choice items seen; priority must present those two first.
 insert into public.family_question_seen(profile_hash,question_id,seen_at) select h2,id,clock_timestamp()-interval '1 second' from public.family_question_catalog where active and choice and id not in ('General knowledge-0','Sport-1') on conflict do nothing;
 delete from public.family_question_seen where profile_hash=h2 and question_id in ('General knowledge-0','Sport-1');
 a:=public.family_speed_deck(cfg,array[h2]);if not((a->'deck'->>0) in ('General knowledge-0','Sport-1') and (a->'deck'->>1) in ('General knowledge-0','Sport-1')) then raise exception 'Cycle boundary repeated before last unseen';end if;
 if (select count(distinct value) from jsonb_array_elements_text(a->'deck'))<>12 then raise exception 'Within-round repeat';end if;
 perform public.family_question_record(h2,a->'deck'->>0,'Mixed','mixed',true,'cycle-first');
 perform public.family_question_record(h2,a->'deck'->>1,'Mixed','mixed',true,'cycle-second');
 select count(*) into before_n from public.family_question_seen where profile_hash=h2;
 perform public.family_question_record(h2,a->'deck'->>2,'Mixed','mixed',true,'cycle-third');
 if (select count(*) from public.family_question_seen where profile_hash=h2)<>before_n then raise exception 'Cycle reset deleted historical rows';end if;
 b:=public.family_question_profile(h2);if not(b->'cycles' ? 'Mixed|mixed|choice') then raise exception 'MC cycle not recorded';end if;
end $$;
select 'Weighted server rounds, alias dedup, isolated category cycle, shared history across rooms, full-pool exhaustion boundary passed' as result,(select count(*) from public.family_question_catalog where active) as questions,(select count(*) from public.family_question_catalog where active and choice) as multiple_choice;
rollback;
