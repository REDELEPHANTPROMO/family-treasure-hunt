alter table public.family_question_catalog add column if not exists active boolean not null default true;
alter table public.family_question_catalog add column if not exists fact_key text;
alter table public.family_question_catalog add column if not exists subject text;
alter table public.family_question_catalog add column if not exists subtopic text;
alter table public.family_question_catalog add column if not exists bucket text;
alter table public.family_question_catalog add column if not exists maths boolean not null default false;
alter table public.family_question_catalog add column if not exists weight numeric not null default 0.025;
alter table public.family_question_seen add column if not exists last_event text;
create table public.family_question_cycles(profile_hash text not null references public.family_profiles(id_hash) on delete cascade,scope text not null,started_at timestamptz not null,primary key(profile_hash,scope));
alter table public.family_question_cycles enable row level security;
revoke all on public.family_question_cycles from public,anon,authenticated;
grant select,insert,update on public.family_question_cycles to service_role;
grant update on public.family_question_seen to service_role;
-- Dates remain shared across all games; category cycles never erase question history.
insert into public.family_question_catalog(id,category,level,choice,active,fact_key,subject,subtopic,bucket,maths,weight) values
('p0','Riddles & puzzles','easy',false,true,'p0','piano','other','Logic & riddles',false,0.045),
('p1','Riddles & puzzles','easy',false,true,'p1','towel','other','Logic & riddles',false,0.045),
('p2','Riddles & puzzles','easy',false,true,'p2','silent','mountains','Logic & riddles',false,0.045),
('p3','Riddles & puzzles','easy',false,true,'p3','dates-12','dates','Logic & riddles',false,0.045),
('p4','Riddles & puzzles','easy',false,true,'p4','name','other','Logic & riddles',false,0.045),
('p5','Riddles & puzzles','easy',false,true,'p5','needle','other','Logic & riddles',false,0.045),
('p6','Riddles & puzzles','easy',true,true,'p6','other-32','other','Maths',true,0.055),
('p7','Riddles & puzzles','easy',false,true,'p7','short','language','Logic & riddles',false,0.045),
('p8','Riddles & puzzles','easy',false,true,'p8','other-9','other','Logic & riddles',false,0.045),
('p9','Riddles & puzzles','easy',false,true,'p9','fence','other','Logic & riddles',false,0.045),
('p10','Riddles & puzzles','medium',false,true,'p10','code','other','Logic & riddles',false,0.045),
('p11','Riddles & puzzles','medium',false,true,'p11','other-45','other','Maths',true,0.055),
('p12','Riddles & puzzles','medium',false,true,'p12','other-3','other','Logic & riddles',false,0.045),
('p13','Riddles & puzzles','medium',true,true,'p13','other-49','other','Logic & riddles',false,0.045),
('p14','Riddles & puzzles','medium',false,true,'p14','teapot','language','Logic & riddles',false,0.045),
('p15','Riddles & puzzles','medium',false,true,'p15','tinsel','language','Logic & riddles',false,0.045),
('p16','Riddles & puzzles','medium',false,true,'p16','other-3','other','Logic & riddles',false,0.045),
('p17','Riddles & puzzles','medium',true,true,'p17','other-452','other','Logic & riddles',false,0.045),
('p18','Riddles & puzzles','medium',false,true,'p18','forty','language','Logic & riddles',false,0.045),
('p19','Riddles & puzzles','medium',false,true,'p19','treasure has been found','language','Logic & riddles',false,0.045),
('p20','Riddles & puzzles','hard',true,true,'p20','other-5','other','Maths',true,0.055),
('p21','Riddles & puzzles','hard',false,true,'p21','there','language','Logic & riddles',false,0.045),
('p22','Riddles & puzzles','hard',false,true,'p22','other-312211','other','Logic & riddles',false,0.045),
('p23','Riddles & puzzles','hard',false,true,'p23','other-15','other','Logic & riddles',false,0.045),
('p24','Riddles & puzzles','hard',false,true,'p24','other-20p and 10p','other','Logic & riddles',false,0.045),
('p25','Riddles & puzzles','hard',true,true,'p25','other-20','other','Logic & riddles',false,0.045),
('p26','Riddles & puzzles','hard',false,true,'p26','language-60','language','Logic & riddles',false,0.045),
('p27','Riddles & puzzles','hard',false,true,'p27','mixed','mountains','Logic & riddles',false,0.045),
('p28','Riddles & puzzles','hard',true,true,'p28','other-9','other','Logic & riddles',false,0.045),
('p29','Riddles & puzzles','medium',false,true,'p29','seven','language','Logic & riddles',false,0.045),
('p30','Riddles & puzzles','medium',false,true,'p30','language-s','language','Logic & riddles',false,0.045),
('p31','Riddles & puzzles','hard',false,true,'p31','other-89','other','Logic & riddles',false,0.045),
('p32','Riddles & puzzles','easy',false,true,'p32','stamp','other','Logic & riddles',false,0.045),
('p33','Riddles & puzzles','medium',true,true,'p33','other-10','other','Maths',true,0.055),
('p34','Riddles & puzzles','hard',false,true,'p34','other-36','other','Maths',true,0.055),
('p35','Riddles & puzzles','easy',false,true,'p35','clock','other','Logic & riddles',false,0.045),
('p36','Riddles & puzzles','medium',true,true,'p36','other-40','other','Logic & riddles',false,0.045),
('p37','Riddles & puzzles','hard',true,true,'p37','other-5','other','Logic & riddles',false,0.045),
('p38','Riddles & puzzles','easy',false,true,'p38','bottle','other','Logic & riddles',false,0.045),
('p39','Riddles & puzzles','medium',false,true,'p39','other-10','other','Logic & riddles',false,0.045),
('p40','Christmas','easy',false,true,'p40','christmas','dates','Christmas',false,0.02),
('p41','Christmas','easy',true,true,'p41','rudolph','other','Christmas',false,0.02),
('p42','Christmas','easy',true,true,'p42','christmas','plants','Christmas',false,0.02),
('p43','Christmas','easy',false,true,'p43','christmas','plants','Christmas',false,0.02),
('p44','Christmas','easy',true,true,'p44','christmas','other','Christmas',false,0.02),
('p45','Christmas','easy',false,true,'p45','christmas','other','Christmas',false,0.02),
('p46','Christmas','easy',false,true,'p46','christmas','other','Christmas',false,0.02),
('p47','Christmas','easy',false,true,'p47','candy cane','shapes','Christmas',false,0.02),
('p48','Christmas','easy',true,true,'p48','christmas','animals','Christmas',false,0.02),
('p49','Christmas','easy',false,true,'p49','christmas','other','Christmas',false,0.02),
('p50','Christmas','easy',false,true,'p50','christmas','plants','Christmas',false,0.02),
('p51','Christmas','easy',false,true,'p51','christmas','other','Christmas',false,0.02),
('p52','Christmas','easy',false,true,'p52','santa','other','Christmas',false,0.02),
('p53','Christmas','easy',false,true,'p53','christmas','other','Christmas',false,0.02),
('p54','Christmas','easy',true,true,'p54','frozen','films','Christmas',false,0.02),
('p55','Christmas','medium',true,true,'p55','christmas','other','Christmas',false,0.02),
('p56','Christmas','medium',true,true,'p56','christmas','other','Christmas',false,0.02),
('p57','Christmas','medium',false,true,'p57','christmas','other','Christmas',false,0.02),
('p58','Christmas','medium',false,true,'p58','christmas','plants','Christmas',false,0.02),
('p59','Christmas','medium',true,true,'p59','kevin','other','Christmas',false,0.02),
('p60','Christmas','medium',true,true,'p60','tchaikovsky','people','Christmas',false,0.02),
('p61','Christmas','medium',false,true,'p61','max','other','Christmas',false,0.02),
('p62','Christmas','medium',false,true,'p62','christmas','language','Christmas',false,0.02),
('p63','Christmas','medium',true,true,'p63','christmas','plants','Christmas',false,0.02),
('p64','Christmas','medium',false,true,'p64','new years eve','dates','Christmas',false,0.02),
('p65','Christmas','medium',false,true,'p65','christmas','people','Christmas',false,0.02),
('p66','Christmas','medium',false,true,'p66','christmas','other','Christmas',false,0.02),
('p67','Christmas','medium',false,true,'p67','nutcracker','other','Christmas',false,0.02),
('p68','Christmas','medium',false,true,'p68','water-6','water','Christmas',false,0.02),
('p69','Christmas','medium',false,true,'p69','bethlehem','cities','Christmas',false,0.02),
('p70','Christmas','hard',false,true,'p70','christmas','dates','Christmas',false,0.02),
('p71','Christmas','hard',true,true,'p71','other-18','other','Christmas',false,0.02),
('p72','Christmas','hard',false,true,'p72','christmas','other','Christmas',false,0.02),
('p73','Christmas','hard',false,true,'p73','christmas','other','Maths',true,0.055),
('p74','Christmas','hard',false,true,'p74','gold frankincense myrrh','other','Christmas',false,0.02),
('p75','Christmas','hard',true,true,'p75','spanish','language','Christmas',false,0.02),
('p76','Christmas','hard',false,true,'p76','christmas','other','Christmas',false,0.02),
('p77','Christmas','hard',true,true,'p77','christmas','plants','Christmas',false,0.02),
('p78','Christmas','hard',false,true,'p78','christmas','other','Christmas',false,0.02),
('p79','Christmas','hard',false,true,'p79','wreath','other','Christmas',false,0.02),
('p80','Christmas','hard',false,true,'p80','christmas','other','Christmas',false,0.02),
('p81','Christmas','medium',false,true,'p81','holly','other','Christmas',false,0.02),
('p82','Christmas','easy',false,true,'p82','christmas','other','Christmas',false,0.02),
('p83','Christmas','medium',false,true,'p83','christmas','people','Christmas',false,0.02),
('p84','Christmas','easy',false,true,'p84','christmas','plants','Christmas',false,0.02),
('p85','Christmas','medium',false,true,'p85','gingerbread man','other','Christmas',false,0.02),
('p86','Christmas','medium',false,true,'p86','christmas','other','Christmas',false,0.02),
('p87','Christmas','easy',true,true,'p87','christmas','animals','Christmas',false,0.02),
('p88','Christmas','hard',false,true,'p88','other-43','other','Christmas',false,0.02),
('p89','Christmas','medium',true,true,'p89','other-7','other','Christmas',false,0.02),
('p90','Christmas','easy',false,true,'p90','christmas','other','Christmas',false,0.02),
('p91','General knowledge','easy',true,true,'p91','paris','capital','General knowledge',false,0.4),
('p92','General knowledge','easy',false,true,'p92','spider','other','General knowledge',false,0.4),
('p93','General knowledge','easy',true,true,'p93','mars','physics','General knowledge',false,0.4),
('p94','General knowledge','easy',true,true,'p94','pacific','water','General knowledge',false,0.4),
('p95','General knowledge','easy',false,true,'p95','elephant','animals','General knowledge',false,0.4),
('p96','General knowledge','easy',false,false,'Sport-0','football','sports','General knowledge',false,0.4),
('p97','General knowledge','easy',false,true,'p97','piano','music','General knowledge',false,0.4),
('p98','General knowledge','easy',false,true,'p98','frozen','other','General knowledge',false,0.4),
('p99','General knowledge','easy',false,true,'p99','zebra','animals','General knowledge',false,0.4),
('p100','General knowledge','easy',false,true,'p100','south','other','General knowledge',false,0.4),
('p101','General knowledge','medium',true,true,'p101','jupiter','physics','General knowledge',false,0.4),
('p102','General knowledge','medium',false,true,'p102','other-206','other','General knowledge',false,0.4),
('p103','General knowledge','medium',false,true,'p103','chemistry-au','chemistry','General knowledge',false,0.4),
('p104','General knowledge','medium',true,true,'p104','ottawa','capital','General knowledge',false,0.4),
('p105','General knowledge','medium',false,true,'p105','barcelona','cities','General knowledge',false,0.4),
('p106','General knowledge','medium',true,true,'p106','severn','water','General knowledge',false,0.4),
('p107','General knowledge','medium',false,true,'p107','brazil','language','General knowledge',false,0.4),
('p108','General knowledge','medium',false,true,'p108','baton','music','General knowledge',false,0.4),
('p109','General knowledge','medium',false,true,'p109','ohm','physics','General knowledge',false,0.4),
('p110','General knowledge','medium',false,true,'p110','new zealand','capital','General knowledge',false,0.4),
('p111','General knowledge','hard',false,true,'p111','other-101','other','Maths',true,0.055),
('p112','General knowledge','hard',true,true,'p112','iron','chemistry','General knowledge',false,0.4),
('p113','General knowledge','hard',true,true,'p113','photosynthesis','plants','General knowledge',false,0.4),
('p114','General knowledge','hard',false,true,'p114','shapes-540','shapes','Maths',true,0.055),
('p115','General knowledge','hard',true,true,'p115','iceland','capital','General knowledge',false,0.4),
('p116','General knowledge','hard',true,true,'p116','other-2','other','Maths',true,0.055),
('p117','General knowledge','hard',false,true,'p117','ampere','physics','General knowledge',false,0.4),
('p118','General knowledge','hard',false,true,'p118','prime meridian','other','General knowledge',false,0.4),
('p119','General knowledge','hard',false,true,'p119','shapes-12','shapes','General knowledge',false,0.4),
('p120','General knowledge','hard',true,true,'p120','mantle','other','General knowledge',false,0.4),
('p121','Christmas','easy',false,true,'p121','snow','Christmas anagram','Logic & riddles',false,0.045),
('p122','Christmas','easy',false,true,'p122','frost','Christmas anagram','Logic & riddles',false,0.045),
('p123','Christmas','easy',false,true,'p123','gift','Christmas anagram','Logic & riddles',false,0.045),
('p124','Christmas','easy',false,true,'p124','santa','Christmas anagram','Logic & riddles',false,0.045),
('p125','Christmas','medium',false,true,'p125','santa','Christmas anagram','Logic & riddles',false,0.045),
('p126','Christmas','easy',false,true,'p126','holly','Christmas anagram','Logic & riddles',false,0.045),
('p127','Christmas','medium',false,true,'p127','candle','Christmas anagram','Logic & riddles',false,0.045),
('p128','Christmas','medium',false,true,'p128','ribbon','Christmas anagram','Logic & riddles',false,0.045),
('p129','Christmas','easy',false,true,'p129','star','Christmas anagram','Logic & riddles',false,0.045),
('p130','Christmas','hard',false,true,'p130','reindeer','Christmas anagram','Logic & riddles',false,0.045),
('p131','Christmas','medium',false,true,'p131','turkey','Christmas anagram','Logic & riddles',false,0.045),
('p132','Christmas','medium',false,true,'p132','christmas','Christmas anagram','Logic & riddles',false,0.045),
('p133','Christmas','hard',false,true,'p133','stocking','Christmas anagram','Logic & riddles',false,0.045),
('p134','Christmas','medium',false,true,'p134','garland','Christmas anagram','Logic & riddles',false,0.045),
('p135','Christmas','medium',false,true,'p135','cracker','Christmas anagram','Logic & riddles',false,0.045),
('p136','Christmas','medium',false,true,'p136','bauble','Christmas anagram','Logic & riddles',false,0.045),
('p137','Christmas','medium',false,true,'p137','santa','Christmas anagram','Logic & riddles',false,0.045),
('p138','Christmas','medium',false,true,'p138','christmas','Christmas anagram','Logic & riddles',false,0.045),
('p139','Christmas','medium',false,true,'p139','tinsel','Christmas anagram','Logic & riddles',false,0.045),
('p140','Christmas','hard',false,true,'p140','mistletoe','Christmas anagram','Logic & riddles',false,0.045),
('p141','Secret codes','medium',false,true,'p141','garden','Caesar cipher','Logic & riddles',false,0.045),
('p142','Secret codes','easy',false,true,'p142','garden','Number alphabet','Logic & riddles',false,0.045),
('p143','Secret codes','hard',false,true,'p143','planet','Caesar cipher','Logic & riddles',false,0.045),
('p144','Secret codes','medium',false,true,'p144','planet','Number alphabet','Logic & riddles',false,0.045),
('p145','Secret codes','hard',false,true,'p145','bridge','Caesar cipher','Logic & riddles',false,0.045),
('p146','Secret codes','medium',false,true,'p146','bridge','Number alphabet','Logic & riddles',false,0.045),
('p147','Secret codes','medium',false,true,'p147','castle','Caesar cipher','Logic & riddles',false,0.045),
('p148','Secret codes','easy',false,true,'p148','castle','Number alphabet','Logic & riddles',false,0.045),
('p149','Secret codes','hard',false,true,'p149','rocket','Caesar cipher','Logic & riddles',false,0.045),
('p150','Secret codes','medium',false,true,'p150','rocket','Number alphabet','Logic & riddles',false,0.045),
('p151','Secret codes','hard',false,true,'p151','silver','Caesar cipher','Logic & riddles',false,0.045),
('p152','Secret codes','medium',false,true,'p152','silver','Number alphabet','Logic & riddles',false,0.045),
('p153','Secret codes','medium',false,true,'p153','window','Caesar cipher','Logic & riddles',false,0.045),
('p154','Secret codes','easy',false,true,'p154','window','Number alphabet','Logic & riddles',false,0.045),
('p155','Secret codes','hard',false,true,'p155','forest','Caesar cipher','Logic & riddles',false,0.045),
('p156','Secret codes','medium',false,true,'p156','forest','Number alphabet','Logic & riddles',false,0.045),
('p157','Secret codes','hard',false,true,'p157','puzzle','Caesar cipher','Logic & riddles',false,0.045),
('p158','Secret codes','medium',false,true,'p158','puzzle','Number alphabet','Logic & riddles',false,0.045),
('p159','Secret codes','medium',false,true,'p159','treasure','Caesar cipher','Logic & riddles',false,0.045),
('p160','Secret codes','easy',false,true,'p160','treasure','Number alphabet','Logic & riddles',false,0.045),
('p161','Secret codes','hard',false,true,'p161','rabbit','Caesar cipher','Logic & riddles',false,0.045),
('p162','Secret codes','medium',false,true,'p162','rabbit','Number alphabet','Logic & riddles',false,0.045),
('p163','Secret codes','hard',false,true,'p163','library','Caesar cipher','Logic & riddles',false,0.045),
('p164','Secret codes','medium',false,true,'p164','library','Number alphabet','Logic & riddles',false,0.045),
('p165','Secret codes','medium',false,true,'p165','guitar','Caesar cipher','Logic & riddles',false,0.045),
('p166','Secret codes','easy',false,true,'p166','guitar','Number alphabet','Logic & riddles',false,0.045),
('p167','Secret codes','hard',false,true,'p167','holiday','Caesar cipher','Logic & riddles',false,0.045),
('p168','Secret codes','medium',false,true,'p168','holiday','Number alphabet','Logic & riddles',false,0.045),
('p169','Secret codes','hard',false,true,'p169','cottage','Caesar cipher','Logic & riddles',false,0.045),
('p170','Secret codes','medium',false,true,'p170','cottage','Number alphabet','Logic & riddles',false,0.045),
('p171','Secret codes','medium',false,true,'p171','orange','Caesar cipher','Logic & riddles',false,0.045),
('p172','Secret codes','easy',false,true,'p172','orange','Number alphabet','Logic & riddles',false,0.045),
('p173','Secret codes','hard',false,true,'p173','diamond','Caesar cipher','Logic & riddles',false,0.045),
('p174','Secret codes','medium',false,true,'p174','diamond','Number alphabet','Logic & riddles',false,0.045),
('p175','Secret codes','hard',false,true,'p175','picture','Caesar cipher','Logic & riddles',false,0.045),
('p176','Secret codes','medium',false,true,'p176','picture','Number alphabet','Logic & riddles',false,0.045),
('p177','Secret codes','medium',false,true,'p177','station','Caesar cipher','Logic & riddles',false,0.045),
('p178','Secret codes','easy',false,true,'p178','station','Number alphabet','Logic & riddles',false,0.045),
('p179','Secret codes','hard',false,true,'p179','bicycle','Caesar cipher','Logic & riddles',false,0.045),
('p180','Secret codes','medium',false,true,'p180','bicycle','Number alphabet','Logic & riddles',false,0.045),
('p181','Secret codes','hard',false,true,'p181','kitchen','Caesar cipher','Logic & riddles',false,0.045),
('p182','Secret codes','medium',false,true,'p182','kitchen','Number alphabet','Logic & riddles',false,0.045),
('p183','Secret codes','medium',false,true,'p183','lantern','Caesar cipher','Logic & riddles',false,0.045),
('p184','Secret codes','easy',false,true,'p184','lantern','Number alphabet','Logic & riddles',false,0.045),
('p185','Secret codes','hard',false,true,'p185','penguin','Caesar cipher','Logic & riddles',false,0.045),
('p186','Secret codes','medium',false,true,'p186','penguin','Number alphabet','Logic & riddles',false,0.045),
('p187','Secret codes','hard',false,true,'p187','blanket','Caesar cipher','Logic & riddles',false,0.045),
('p188','Secret codes','medium',false,true,'p188','blanket','Number alphabet','Logic & riddles',false,0.045),
('p189','Secret codes','medium',false,true,'p189','journey','Caesar cipher','Logic & riddles',false,0.045),
('p190','Secret codes','easy',false,true,'p190','journey','Number alphabet','Logic & riddles',false,0.045),
('p191','Secret codes','hard',false,true,'p191','compass','Caesar cipher','Logic & riddles',false,0.045),
('p192','Secret codes','medium',false,true,'p192','compass','Number alphabet','Logic & riddles',false,0.045),
('p193','Secret codes','hard',false,true,'p193','whistle','Caesar cipher','Logic & riddles',false,0.045),
('p194','Secret codes','medium',false,true,'p194','whistle','Number alphabet','Logic & riddles',false,0.045),
('p195','Secret codes','medium',false,true,'p195','rainbow','Caesar cipher','Logic & riddles',false,0.045),
('p196','Secret codes','easy',false,true,'p196','rainbow','Number alphabet','Logic & riddles',false,0.045),
('p197','Secret codes','hard',false,true,'p197','mountain','Caesar cipher','Logic & riddles',false,0.045),
('p198','Secret codes','medium',false,true,'p198','mountain','Number alphabet','Logic & riddles',false,0.045),
('p199','Secret codes','hard',false,true,'p199','waterfall','Caesar cipher','Logic & riddles',false,0.045),
('p200','Secret codes','medium',false,true,'p200','waterfall','Number alphabet','Logic & riddles',false,0.045),
('p201','Secret codes','medium',false,true,'p201','elephant','Caesar cipher','Logic & riddles',false,0.045),
('p202','Secret codes','easy',false,true,'p202','elephant','Number alphabet','Logic & riddles',false,0.045),
('p203','Secret codes','hard',false,true,'p203','sunshine','Caesar cipher','Logic & riddles',false,0.045),
('p204','Secret codes','medium',false,true,'p204','sunshine','Number alphabet','Logic & riddles',false,0.045),
('p205','Secret codes','hard',false,true,'p205','umbrella','Caesar cipher','Logic & riddles',false,0.045),
('p206','Secret codes','medium',false,true,'p206','umbrella','Number alphabet','Logic & riddles',false,0.045),
('p207','Secret codes','medium',false,true,'p207','meadow','Caesar cipher','Logic & riddles',false,0.045),
('p208','Secret codes','easy',false,true,'p208','meadow','Number alphabet','Logic & riddles',false,0.045),
('p209','Secret codes','hard',false,true,'p209','butterfly','Caesar cipher','Logic & riddles',false,0.045),
('p210','Secret codes','medium',false,true,'p210','butterfly','Number alphabet','Logic & riddles',false,0.045),
('p211','Secret codes','hard',false,true,'p211','backpack','Caesar cipher','Logic & riddles',false,0.045),
('p212','Secret codes','medium',false,true,'p212','backpack','Number alphabet','Logic & riddles',false,0.045),
('p213','Secret codes','medium',false,true,'p213','telescope','Caesar cipher','Logic & riddles',false,0.045),
('p214','Secret codes','easy',false,true,'p214','telescope','Number alphabet','Logic & riddles',false,0.045),
('p215','Secret codes','hard',false,true,'p215','keyboard','Caesar cipher','Logic & riddles',false,0.045),
('p216','Secret codes','medium',false,true,'p216','keyboard','Number alphabet','Logic & riddles',false,0.045),
('p217','Secret codes','hard',false,true,'p217','sandcastle','Caesar cipher','Logic & riddles',false,0.045),
('p218','Secret codes','medium',false,true,'p218','sandcastle','Number alphabet','Logic & riddles',false,0.045),
('p219','Secret codes','medium',false,true,'p219','snowflake','Caesar cipher','Logic & riddles',false,0.045),
('p220','Secret codes','easy',false,true,'p220','snowflake','Number alphabet','Logic & riddles',false,0.045),
('p221','Number puzzles','easy',false,true,'p221','Addition-6','Addition','Maths',true,0.055),
('p222','Number puzzles','medium',false,true,'p222','Multiplication-9','Multiplication','Maths',true,0.055),
('p223','Number puzzles','hard',true,true,'p223','Discount-54','Discount','Maths',true,0.055),
('p224','Logic','medium',false,true,'p224','Arithmetic sequence-15','Arithmetic sequence','Maths',true,0.055),
('p225','Number puzzles','medium',false,true,'p225','Elapsed time-25','Elapsed time','Maths',true,0.055),
('p226','Logic','hard',true,true,'p226','Consecutive numbers-9','Consecutive numbers','Maths',true,0.055),
('p227','Number puzzles','easy',true,true,'p227','Subtraction-9','Subtraction','Maths',true,0.055),
('p228','Logic','hard',false,true,'p228','Growing differences-23','Growing differences','Maths',true,0.055),
('p229','Number puzzles','medium',false,true,'p229','Change-10','Change','Maths',true,0.055),
('p230','Number puzzles','hard',true,true,'p230','Square difference-17','Square difference','Maths',true,0.055),
('p231','Number puzzles','easy',true,true,'p231','Addition-8','Addition','Maths',true,0.055),
('p232','Number puzzles','medium',false,true,'p232','Multiplication-16','Multiplication','Maths',true,0.055),
('p233','Number puzzles','hard',false,true,'p233','Discount-68','Discount','Maths',true,0.055),
('p234','Logic','medium',true,true,'p234','Arithmetic sequence-20','Arithmetic sequence','Maths',true,0.055),
('p235','Number puzzles','medium',true,true,'p235','Elapsed time-28','Elapsed time','Maths',true,0.055),
('p236','Logic','hard',false,true,'p236','Consecutive numbers-10','Consecutive numbers','Maths',true,0.055),
('p237','Number puzzles','easy',false,true,'p237','Subtraction-12','Subtraction','Maths',true,0.055),
('p238','Logic','hard',true,true,'p238','Growing differences-28','Growing differences','Maths',true,0.055),
('p239','Number puzzles','medium',true,true,'p239','Change-11','Change','Maths',true,0.055),
('p240','Number puzzles','hard',false,true,'p240','Square difference-19','Square difference','Maths',true,0.055),
('p241','Number puzzles','easy',false,true,'p241','Addition-10','Addition','Maths',true,0.055),
('p242','Number puzzles','medium',true,true,'p242','Multiplication-25','Multiplication','Maths',true,0.055),
('p243','Number puzzles','hard',false,true,'p243','Discount-80','Discount','Maths',true,0.055),
('p244','Logic','medium',false,true,'p244','Arithmetic sequence-25','Arithmetic sequence','Maths',true,0.055),
('p245','Number puzzles','medium',true,true,'p245','Elapsed time-31','Elapsed time','Maths',true,0.055),
('p246','Logic','hard',true,true,'p246','Consecutive numbers-11','Consecutive numbers','Maths',true,0.055),
('p247','Number puzzles','easy',false,true,'p247','Subtraction-15','Subtraction','Maths',true,0.055),
('p248','Logic','hard',false,true,'p248','Growing differences-33','Growing differences','Maths',true,0.055),
('p249','Number puzzles','medium',true,true,'p249','Change-12','Change','Maths',true,0.055),
('p250','Number puzzles','hard',true,true,'p250','Square difference-21','Square difference','Maths',true,0.055),
('p251','Number puzzles','easy',false,true,'p251','Addition-12','Addition','Maths',true,0.055),
('p252','Number puzzles','medium',false,true,'p252','Multiplication-36','Multiplication','Maths',true,0.055),
('p253','Number puzzles','hard',true,true,'p253','Discount-90','Discount','Maths',true,0.055),
('p254','Logic','medium',true,true,'p254','Arithmetic sequence-30','Arithmetic sequence','Maths',true,0.055),
('p255','Number puzzles','medium',false,true,'p255','Elapsed time-34','Elapsed time','Maths',true,0.055),
('p256','Logic','hard',false,true,'p256','Consecutive numbers-12','Consecutive numbers','Maths',true,0.055),
('p257','Number puzzles','easy',true,true,'p257','Subtraction-18','Subtraction','Maths',true,0.055),
('p258','Logic','hard',true,true,'p258','Growing differences-38','Growing differences','Maths',true,0.055),
('p259','Number puzzles','medium',false,true,'p259','Change-13','Change','Maths',true,0.055),
('p260','Number puzzles','hard',false,true,'p260','Square difference-23','Square difference','Maths',true,0.055),
('p261','Number puzzles','easy',true,true,'p261','Addition-14','Addition','Maths',true,0.055),
('p262','Number puzzles','medium',true,true,'p262','Multiplication-49','Multiplication','Maths',true,0.055),
('p263','Number puzzles','hard',false,true,'p263','Discount-98','Discount','Maths',true,0.055),
('p264','Logic','medium',true,true,'p264','Arithmetic sequence-35','Arithmetic sequence','Maths',true,0.055),
('p265','Number puzzles','medium',true,true,'p265','Elapsed time-37','Elapsed time','Maths',true,0.055),
('p266','Logic','hard',false,true,'p266','Consecutive numbers-13','Consecutive numbers','Maths',true,0.055),
('p267','Number puzzles','easy',false,true,'p267','Subtraction-21','Subtraction','Maths',true,0.055),
('p268','Logic','hard',true,true,'p268','Growing differences-43','Growing differences','Maths',true,0.055),
('p269','Number puzzles','medium',true,true,'p269','Change-14','Change','Maths',true,0.055),
('p270','Number puzzles','hard',false,true,'p270','Square difference-25','Square difference','Maths',true,0.055),
('p271','Number puzzles','easy',false,true,'p271','Addition-16','Addition','Maths',true,0.055),
('p272','Number puzzles','medium',true,true,'p272','Multiplication-64','Multiplication','Maths',true,0.055),
('p273','Number puzzles','hard',true,true,'p273','Discount-104','Discount','Maths',true,0.055),
('p274','Logic','medium',false,true,'p274','Arithmetic sequence-40','Arithmetic sequence','Maths',true,0.055),
('p275','Number puzzles','medium',false,true,'p275','Elapsed time-40','Elapsed time','Maths',true,0.055),
('p276','Logic','hard',true,true,'p276','Consecutive numbers-14','Consecutive numbers','Maths',true,0.055),
('p277','Number puzzles','easy',true,true,'p277','Subtraction-24','Subtraction','Maths',true,0.055),
('p278','Logic','hard',false,true,'p278','Growing differences-48','Growing differences','Maths',true,0.055),
('p279','Number puzzles','medium',false,true,'p279','Change-15','Change','Maths',true,0.055),
('p280','Number puzzles','hard',true,true,'p280','Square difference-27','Square difference','Maths',true,0.055),
('p281','Number puzzles','easy',true,true,'p281','Addition-18','Addition','Maths',true,0.055),
('p282','Number puzzles','medium',false,true,'p282','Multiplication-81','Multiplication','Maths',true,0.055),
('p283','Number puzzles','hard',false,true,'p283','Discount-108','Discount','Maths',true,0.055),
('p284','Logic','medium',true,true,'p284','Arithmetic sequence-45','Arithmetic sequence','Maths',true,0.055),
('p285','Number puzzles','medium',false,true,'p285','Elapsed time-43','Elapsed time','Maths',true,0.055),
('p286','Logic','hard',false,true,'p286','Consecutive numbers-15','Consecutive numbers','Maths',true,0.055),
('p287','Number puzzles','easy',true,true,'p287','Subtraction-27','Subtraction','Maths',true,0.055),
('p288','Logic','hard',true,true,'p288','Growing differences-53','Growing differences','Maths',true,0.055),
('p289','Number puzzles','medium',false,true,'p289','Change-16','Change','Maths',true,0.055),
('p290','Number puzzles','hard',false,true,'p290','Square difference-29','Square difference','Maths',true,0.055),
('p291','Number puzzles','easy',true,true,'p291','Addition-20','Addition','Maths',true,0.055),
('p292','Number puzzles','medium',true,true,'p292','Multiplication-100','Multiplication','Maths',true,0.055),
('p293','Number puzzles','hard',false,true,'p293','Discount-110','Discount','Maths',true,0.055),
('p294','Logic','medium',false,true,'p294','Arithmetic sequence-50','Arithmetic sequence','Maths',true,0.055),
('p295','Number puzzles','medium',true,true,'p295','Elapsed time-46','Elapsed time','Maths',true,0.055),
('p296','Logic','hard',true,true,'p296','Consecutive numbers-16','Consecutive numbers','Maths',true,0.055),
('p297','Number puzzles','easy',false,true,'p297','Subtraction-30','Subtraction','Maths',true,0.055),
('p298','Logic','hard',false,true,'p298','Growing differences-58','Growing differences','Maths',true,0.055),
('p299','Number puzzles','medium',true,true,'p299','Change-17','Change','Maths',true,0.055),
('p300','Number puzzles','hard',true,true,'p300','Square difference-31','Square difference','Maths',true,0.055),
('p301','Number puzzles','easy',false,true,'p301','Addition-14','Addition','Maths',true,0.055),
('p302','Number puzzles','medium',false,true,'p302','Multiplication-33','Multiplication','Maths',true,0.055),
('p303','Number puzzles','hard',true,true,'p303','Discount-110','Discount','Maths',true,0.055),
('p304','Logic','medium',false,true,'p304','Arithmetic sequence-23','Arithmetic sequence','Maths',true,0.055),
('p305','Number puzzles','medium',false,true,'p305','Elapsed time-49','Elapsed time','Maths',true,0.055),
('p306','Logic','hard',true,true,'p306','Consecutive numbers-17','Consecutive numbers','Maths',true,0.055),
('p307','Number puzzles','easy',true,true,'p307','Subtraction-33','Subtraction','Maths',true,0.055),
('p308','Logic','hard',false,true,'p308','Growing differences-63','Growing differences','Maths',true,0.055),
('p309','Number puzzles','medium',false,true,'p309','Change-18','Change','Maths',true,0.055),
('p310','Number puzzles','hard',true,true,'p310','Square difference-33','Square difference','Maths',true,0.055),
('p311','Number puzzles','easy',true,true,'p311','Addition-16','Addition','Maths',true,0.055),
('p312','Number puzzles','medium',false,true,'p312','Multiplication-48','Multiplication','Maths',true,0.055),
('p313','Number puzzles','hard',false,true,'p313','Discount-216','Discount','Maths',true,0.055),
('p314','Logic','medium',true,true,'p314','Arithmetic sequence-28','Arithmetic sequence','Maths',true,0.055),
('p315','Number puzzles','medium',true,true,'p315','Elapsed time-52','Elapsed time','Maths',true,0.055),
('p316','Logic','hard',false,true,'p316','Consecutive numbers-18','Consecutive numbers','Maths',true,0.055),
('p317','Number puzzles','easy',false,true,'p317','Subtraction-36','Subtraction','Maths',true,0.055),
('p318','Logic','hard',true,true,'p318','Growing differences-32','Growing differences','Maths',true,0.055),
('p319','Number puzzles','medium',true,true,'p319','Change-19','Change','Maths',true,0.055),
('p320','Number puzzles','hard',false,true,'p320','Square difference-35','Square difference','Maths',true,0.055),
('p321','Number puzzles','easy',false,true,'p321','Addition-18','Addition','Maths',true,0.055),
('p322','Number puzzles','medium',true,true,'p322','Multiplication-65','Multiplication','Maths',true,0.055),
('p323','Number puzzles','hard',true,true,'p323','Discount-221','Discount','Maths',true,0.055),
('p324','Logic','medium',false,true,'p324','Arithmetic sequence-33','Arithmetic sequence','Maths',true,0.055),
('p325','Number puzzles','medium',true,true,'p325','Elapsed time-55','Elapsed time','Maths',true,0.055),
('p326','Logic','hard',true,true,'p326','Consecutive numbers-19','Consecutive numbers','Maths',true,0.055),
('p327','Number puzzles','easy',false,true,'p327','Subtraction-39','Subtraction','Maths',true,0.055),
('p328','Logic','hard',false,true,'p328','Growing differences-37','Growing differences','Maths',true,0.055),
('p329','Number puzzles','medium',true,true,'p329','Change-20','Change','Maths',true,0.055),
('p330','Number puzzles','hard',true,true,'p330','Square difference-37','Square difference','Maths',true,0.055),
('p331','Number puzzles','easy',false,true,'p331','Addition-20','Addition','Maths',true,0.055),
('p332','Number puzzles','medium',false,true,'p332','Multiplication-84','Multiplication','Maths',true,0.055),
('p333','Number puzzles','hard',true,true,'p333','Discount-224','Discount','Maths',true,0.055),
('p334','Logic','medium',true,true,'p334','Arithmetic sequence-38','Arithmetic sequence','Maths',true,0.055),
('p335','Number puzzles','medium',false,true,'p335','Elapsed time-58','Elapsed time','Maths',true,0.055),
('p336','Logic','hard',false,true,'p336','Consecutive numbers-20','Consecutive numbers','Maths',true,0.055),
('p337','Number puzzles','easy',true,true,'p337','Subtraction-42','Subtraction','Maths',true,0.055),
('p338','Logic','hard',true,true,'p338','Growing differences-42','Growing differences','Maths',true,0.055),
('p339','Number puzzles','medium',false,true,'p339','Change-21','Change','Maths',true,0.055),
('p340','Number puzzles','hard',false,true,'p340','Square difference-39','Square difference','Maths',true,0.055),
('p341','Number puzzles','easy',true,true,'p341','Addition-22','Addition','Maths',true,0.055),
('p342','Number puzzles','medium',true,true,'p342','Multiplication-105','Multiplication','Maths',true,0.055),
('p343','Number puzzles','hard',false,true,'p343','Discount-225','Discount','Maths',true,0.055),
('p344','Logic','medium',true,true,'p344','Arithmetic sequence-43','Arithmetic sequence','Maths',true,0.055),
('p345','Number puzzles','medium',true,true,'p345','Elapsed time-61','Elapsed time','Maths',true,0.055),
('p346','Logic','hard',false,true,'p346','Consecutive numbers-21','Consecutive numbers','Maths',true,0.055),
('p347','Number puzzles','easy',false,true,'p347','Subtraction-45','Subtraction','Maths',true,0.055),
('p348','Logic','hard',true,true,'p348','Growing differences-47','Growing differences','Maths',true,0.055),
('p349','Number puzzles','medium',true,true,'p349','Change-22','Change','Maths',true,0.055),
('p350','Number puzzles','hard',false,true,'p350','Square difference-41','Square difference','Maths',true,0.055),
('p351','Number puzzles','easy',false,true,'p351','Addition-24','Addition','Maths',true,0.055),
('p352','Number puzzles','medium',true,true,'p352','Multiplication-128','Multiplication','Maths',true,0.055),
('p353','Number puzzles','hard',true,true,'p353','Discount-224','Discount','Maths',true,0.055),
('p354','Logic','medium',false,true,'p354','Arithmetic sequence-48','Arithmetic sequence','Maths',true,0.055),
('p355','Number puzzles','medium',false,true,'p355','Elapsed time-64','Elapsed time','Maths',true,0.055),
('p356','Logic','hard',true,true,'p356','Consecutive numbers-22','Consecutive numbers','Maths',true,0.055),
('p357','Number puzzles','easy',true,true,'p357','Subtraction-48','Subtraction','Maths',true,0.055),
('p358','Logic','hard',false,true,'p358','Growing differences-52','Growing differences','Maths',true,0.055),
('p359','Number puzzles','medium',false,true,'p359','Change-23','Change','Maths',true,0.055),
('p360','Number puzzles','hard',true,true,'p360','Square difference-43','Square difference','Maths',true,0.055),
('p361','Number puzzles','easy',true,true,'p361','Addition-26','Addition','Maths',true,0.055),
('p362','Number puzzles','medium',false,true,'p362','Multiplication-153','Multiplication','Maths',true,0.055),
('p363','Number puzzles','hard',false,true,'p363','Discount-221','Discount','Maths',true,0.055),
('p364','Logic','medium',true,true,'p364','Arithmetic sequence-53','Arithmetic sequence','Maths',true,0.055),
('p365','Number puzzles','medium',false,true,'p365','Elapsed time-67','Elapsed time','Maths',true,0.055),
('p366','Logic','hard',false,true,'p366','Consecutive numbers-23','Consecutive numbers','Maths',true,0.055),
('p367','Number puzzles','easy',true,true,'p367','Subtraction-51','Subtraction','Maths',true,0.055),
('p368','Logic','hard',true,true,'p368','Growing differences-57','Growing differences','Maths',true,0.055),
('p369','Number puzzles','medium',false,true,'p369','Change-24','Change','Maths',true,0.055),
('p370','Number puzzles','hard',false,true,'p370','Square difference-45','Square difference','Maths',true,0.055),
('p371','Number puzzles','easy',true,true,'p371','Addition-28','Addition','Maths',true,0.055),
('p372','Number puzzles','medium',true,true,'p372','Multiplication-180','Multiplication','Maths',true,0.055),
('p373','Number puzzles','hard',false,true,'p373','Discount-216','Discount','Maths',true,0.055),
('p374','Logic','medium',false,true,'p374','Arithmetic sequence-58','Arithmetic sequence','Maths',true,0.055),
('p375','Number puzzles','medium',true,true,'p375','Elapsed time-70','Elapsed time','Maths',true,0.055),
('p376','Logic','hard',true,true,'p376','Consecutive numbers-24','Consecutive numbers','Maths',true,0.055),
('p377','Number puzzles','easy',false,true,'p377','Subtraction-54','Subtraction','Maths',true,0.055),
('p378','Logic','hard',false,true,'p378','Growing differences-62','Growing differences','Maths',true,0.055),
('p379','Number puzzles','medium',true,true,'p379','Change-25','Change','Maths',true,0.055),
('p380','Number puzzles','hard',true,true,'p380','Square difference-47','Square difference','Maths',true,0.055),
('p381','Number puzzles','easy',false,true,'p381','Addition-22','Addition','Maths',true,0.055),
('p382','Number puzzles','medium',false,true,'p382','Multiplication-57','Multiplication','Maths',true,0.055),
('p383','Number puzzles','hard',true,true,'p383','Discount-209','Discount','Maths',true,0.055),
('p384','Logic','medium',true,true,'p384','Arithmetic sequence-31','Arithmetic sequence','Maths',true,0.055),
('p385','Number puzzles','medium',false,true,'p385','Elapsed time-73','Elapsed time','Maths',true,0.055),
('p386','Logic','hard',true,true,'p386','Consecutive numbers-25','Consecutive numbers','Maths',true,0.055),
('p387','Number puzzles','easy',true,true,'p387','Subtraction-57','Subtraction','Maths',true,0.055),
('p388','Logic','hard',false,true,'p388','Growing differences-67','Growing differences','Maths',true,0.055),
('p389','Number puzzles','medium',false,true,'p389','Change-26','Change','Maths',true,0.055),
('p390','Number puzzles','hard',true,true,'p390','Square difference-49','Square difference','Maths',true,0.055),
('p391','Number puzzles','easy',true,true,'p391','Addition-24','Addition','Maths',true,0.055),
('p392','Number puzzles','medium',false,true,'p392','Multiplication-80','Multiplication','Maths',true,0.055),
('p393','Number puzzles','hard',false,true,'p393','Discount-200','Discount','Maths',true,0.055),
('p394','Logic','medium',true,true,'p394','Arithmetic sequence-36','Arithmetic sequence','Maths',true,0.055),
('p395','Number puzzles','medium',true,true,'p395','Elapsed time-76','Elapsed time','Maths',true,0.055),
('p396','Logic','hard',false,true,'p396','Consecutive numbers-26','Consecutive numbers','Maths',true,0.055),
('p397','Number puzzles','easy',false,true,'p397','Subtraction-60','Subtraction','Maths',true,0.055),
('p398','Logic','hard',true,true,'p398','Growing differences-72','Growing differences','Maths',true,0.055),
('p399','Number puzzles','medium',true,true,'p399','Change-27','Change','Maths',true,0.055),
('p400','Number puzzles','hard',false,true,'p400','Square difference-51','Square difference','Maths',true,0.055),
('p401','Number puzzles','easy',false,true,'p401','Addition-26','Addition','Maths',true,0.055),
('p402','Number puzzles','medium',true,true,'p402','Multiplication-105','Multiplication','Maths',true,0.055),
('p403','Number puzzles','hard',true,true,'p403','Discount-378','Discount','Maths',true,0.055),
('p404','Logic','medium',false,true,'p404','Arithmetic sequence-41','Arithmetic sequence','Maths',true,0.055),
('p405','Number puzzles','medium',true,true,'p405','Elapsed time-79','Elapsed time','Maths',true,0.055),
('p406','Logic','hard',true,true,'p406','Consecutive numbers-27','Consecutive numbers','Maths',true,0.055),
('p407','Number puzzles','easy',false,true,'p407','Subtraction-63','Subtraction','Maths',true,0.055),
('p408','Logic','hard',false,true,'p408','Growing differences-41','Growing differences','Maths',true,0.055),
('p409','Number puzzles','medium',true,true,'p409','Change-28','Change','Maths',true,0.055),
('p410','Number puzzles','hard',true,true,'p410','Square difference-53','Square difference','Maths',true,0.055),
('p411','Number puzzles','easy',false,true,'p411','Addition-28','Addition','Maths',true,0.055),
('p412','Number puzzles','medium',false,true,'p412','Multiplication-132','Multiplication','Maths',true,0.055),
('p413','Number puzzles','hard',true,true,'p413','Discount-374','Discount','Maths',true,0.055),
('p414','Logic','medium',true,true,'p414','Arithmetic sequence-46','Arithmetic sequence','Maths',true,0.055),
('p415','Number puzzles','medium',false,true,'p415','Elapsed time-82','Elapsed time','Maths',true,0.055),
('p416','Logic','hard',false,true,'p416','Consecutive numbers-28','Consecutive numbers','Maths',true,0.055),
('p417','Number puzzles','easy',true,true,'p417','Subtraction-66','Subtraction','Maths',true,0.055),
('p418','Logic','hard',true,true,'p418','Growing differences-46','Growing differences','Maths',true,0.055),
('p419','Number puzzles','medium',false,true,'p419','Change-29','Change','Maths',true,0.055),
('p420','Number puzzles','hard',false,true,'p420','Square difference-55','Square difference','Maths',true,0.055),
('p421','Number puzzles','easy',true,true,'p421','Addition-30','Addition','Maths',true,0.055),
('p422','Number puzzles','medium',true,true,'p422','Multiplication-161','Multiplication','Maths',true,0.055),
('p423','Number puzzles','hard',false,true,'p423','Discount-368','Discount','Maths',true,0.055),
('p424','Logic','medium',false,true,'p424','Arithmetic sequence-51','Arithmetic sequence','Maths',true,0.055),
('p425','Number puzzles','medium',true,true,'p425','Elapsed time-85','Elapsed time','Maths',true,0.055),
('p426','Logic','hard',false,true,'p426','Consecutive numbers-29','Consecutive numbers','Maths',true,0.055),
('p427','Number puzzles','easy',false,true,'p427','Subtraction-69','Subtraction','Maths',true,0.055),
('p428','Logic','hard',true,true,'p428','Growing differences-51','Growing differences','Maths',true,0.055),
('p429','Number puzzles','medium',true,true,'p429','Change-30','Change','Maths',true,0.055),
('p430','Number puzzles','hard',false,true,'p430','Square difference-57','Square difference','Maths',true,0.055),
('p431','Number puzzles','easy',false,true,'p431','Addition-32','Addition','Maths',true,0.055),
('p432','Number puzzles','medium',true,true,'p432','Multiplication-192','Multiplication','Maths',true,0.055),
('p433','Number puzzles','hard',true,true,'p433','Discount-360','Discount','Maths',true,0.055),
('p434','Logic','medium',false,true,'p434','Arithmetic sequence-56','Arithmetic sequence','Maths',true,0.055),
('p435','Number puzzles','medium',false,true,'p435','Elapsed time-88','Elapsed time','Maths',true,0.055),
('p436','Logic','hard',true,true,'p436','Consecutive numbers-30','Consecutive numbers','Maths',true,0.055),
('p437','Number puzzles','easy',true,true,'p437','Subtraction-72','Subtraction','Maths',true,0.055),
('p438','Logic','hard',false,true,'p438','Growing differences-56','Growing differences','Maths',true,0.055),
('p439','Number puzzles','medium',false,true,'p439','Change-31','Change','Maths',true,0.055),
('p440','Number puzzles','hard',true,true,'p440','Square difference-59','Square difference','Maths',true,0.055),
('p441','Number puzzles','easy',true,true,'p441','Addition-34','Addition','Maths',true,0.055),
('p442','Number puzzles','medium',false,true,'p442','Multiplication-225','Multiplication','Maths',true,0.055),
('p443','Number puzzles','hard',false,true,'p443','Discount-350','Discount','Maths',true,0.055),
('p444','Logic','medium',true,true,'p444','Arithmetic sequence-61','Arithmetic sequence','Maths',true,0.055),
('p445','Number puzzles','medium',true,true,'p445','Elapsed time-91','Elapsed time','Maths',true,0.055),
('p446','Logic','hard',false,true,'p446','Consecutive numbers-31','Consecutive numbers','Maths',true,0.055),
('p447','Number puzzles','easy',true,true,'p447','Subtraction-75','Subtraction','Maths',true,0.055),
('p448','Logic','hard',true,true,'p448','Growing differences-61','Growing differences','Maths',true,0.055),
('p449','Number puzzles','medium',false,true,'p449','Change-32','Change','Maths',true,0.055),
('p450','Number puzzles','hard',false,true,'p450','Square difference-61','Square difference','Maths',true,0.055),
('p451','Number puzzles','easy',true,true,'p451','Addition-36','Addition','Maths',true,0.055),
('p452','Number puzzles','medium',true,true,'p452','Multiplication-260','Multiplication','Maths',true,0.055),
('p453','Number puzzles','hard',false,true,'p453','Discount-338','Discount','Maths',true,0.055),
('p454','Logic','medium',false,true,'p454','Arithmetic sequence-66','Arithmetic sequence','Maths',true,0.055),
('p455','Number puzzles','medium',true,true,'p455','Elapsed time-94','Elapsed time','Maths',true,0.055),
('p456','Logic','hard',true,true,'p456','Consecutive numbers-32','Consecutive numbers','Maths',true,0.055),
('p457','Number puzzles','easy',false,true,'p457','Subtraction-78','Subtraction','Maths',true,0.055),
('p458','Logic','hard',false,true,'p458','Growing differences-66','Growing differences','Maths',true,0.055),
('p459','Number puzzles','medium',true,true,'p459','Change-33','Change','Maths',true,0.055),
('p460','Number puzzles','hard',true,true,'p460','Square difference-63','Square difference','Maths',true,0.055),
('p461','Number puzzles','easy',false,true,'p461','Addition-30','Addition','Maths',true,0.055),
('p462','Number puzzles','medium',false,true,'p462','Multiplication-81','Multiplication','Maths',true,0.055),
('p463','Number puzzles','hard',true,true,'p463','Discount-324','Discount','Maths',true,0.055),
('p464','Logic','medium',true,true,'p464','Arithmetic sequence-39','Arithmetic sequence','Maths',true,0.055),
('p465','Number puzzles','medium',false,true,'p465','Elapsed time-97','Elapsed time','Maths',true,0.055),
('p466','Logic','hard',true,true,'p466','Consecutive numbers-33','Consecutive numbers','Maths',true,0.055),
('p467','Number puzzles','easy',true,true,'p467','Subtraction-81','Subtraction','Maths',true,0.055),
('p468','Logic','hard',false,true,'p468','Growing differences-71','Growing differences','Maths',true,0.055),
('p469','Number puzzles','medium',false,true,'p469','Change-34','Change','Maths',true,0.055),
('p470','Number puzzles','hard',true,true,'p470','Square difference-65','Square difference','Maths',true,0.055),
('p471','Number puzzles','easy',true,true,'p471','Addition-32','Addition','Maths',true,0.055),
('p472','Number puzzles','medium',false,true,'p472','Multiplication-112','Multiplication','Maths',true,0.055),
('p473','Number puzzles','hard',false,true,'p473','Discount-308','Discount','Maths',true,0.055),
('p474','Logic','medium',true,true,'p474','Arithmetic sequence-44','Arithmetic sequence','Maths',true,0.055),
('p475','Number puzzles','medium',true,true,'p475','Elapsed time-100','Elapsed time','Maths',true,0.055),
('p476','Logic','hard',false,true,'p476','Consecutive numbers-34','Consecutive numbers','Maths',true,0.055),
('p477','Number puzzles','easy',false,true,'p477','Subtraction-84','Subtraction','Maths',true,0.055),
('p478','Logic','hard',true,true,'p478','Growing differences-76','Growing differences','Maths',true,0.055),
('p479','Number puzzles','medium',true,true,'p479','Change-35','Change','Maths',true,0.055),
('p480','Number puzzles','hard',false,true,'p480','Square difference-67','Square difference','Maths',true,0.055),
('p481','Number puzzles','easy',false,true,'p481','Addition-34','Addition','Maths',true,0.055),
('p482','Number puzzles','medium',true,true,'p482','Multiplication-145','Multiplication','Maths',true,0.055),
('p483','Number puzzles','hard',true,true,'p483','Discount-290','Discount','Maths',true,0.055),
('p484','Logic','medium',false,true,'p484','Arithmetic sequence-49','Arithmetic sequence','Maths',true,0.055),
('p485','Number puzzles','medium',false,true,'p485','Elapsed time-103','Elapsed time','Maths',true,0.055),
('p486','Logic','hard',true,true,'p486','Consecutive numbers-35','Consecutive numbers','Maths',true,0.055),
('p487','Number puzzles','easy',false,true,'p487','Subtraction-87','Subtraction','Maths',true,0.055),
('p488','Logic','hard',false,true,'p488','Growing differences-81','Growing differences','Maths',true,0.055),
('p489','Number puzzles','medium',true,true,'p489','Change-36','Change','Maths',true,0.055),
('p490','Number puzzles','hard',true,true,'p490','Square difference-69','Square difference','Maths',true,0.055),
('p491','Number puzzles','easy',false,true,'p491','Addition-36','Addition','Maths',true,0.055),
('p492','Number puzzles','medium',false,true,'p492','Multiplication-180','Multiplication','Maths',true,0.055),
('p493','Number puzzles','hard',true,true,'p493','Discount-540','Discount','Maths',true,0.055),
('p494','Logic','medium',true,true,'p494','Arithmetic sequence-54','Arithmetic sequence','Maths',true,0.055),
('p495','Number puzzles','medium',false,true,'p495','Elapsed time-106','Elapsed time','Maths',true,0.055),
('p496','Logic','hard',false,true,'p496','Consecutive numbers-36','Consecutive numbers','Maths',true,0.055),
('p497','Number puzzles','easy',true,true,'p497','Subtraction-90','Subtraction','Maths',true,0.055),
('p498','Logic','hard',true,true,'p498','Growing differences-50','Growing differences','Maths',true,0.055),
('p499','Number puzzles','medium',false,true,'p499','Change-37','Change','Maths',true,0.055),
('p500','Number puzzles','hard',false,true,'p500','Square difference-71','Square difference','Maths',true,0.055),
('p501','Number puzzles','easy',true,true,'p501','Addition-38','Addition','Maths',true,0.055),
('p502','Number puzzles','medium',true,true,'p502','Multiplication-217','Multiplication','Maths',true,0.055),
('p503','Number puzzles','hard',false,true,'p503','Discount-527','Discount','Maths',true,0.055),
('p504','Logic','medium',false,true,'p504','Arithmetic sequence-59','Arithmetic sequence','Maths',true,0.055),
('p505','Number puzzles','medium',true,true,'p505','Elapsed time-109','Elapsed time','Maths',true,0.055),
('p506','Logic','hard',true,true,'p506','Consecutive numbers-37','Consecutive numbers','Maths',true,0.055),
('p507','Number puzzles','easy',false,true,'p507','Subtraction-93','Subtraction','Maths',true,0.055),
('p508','Logic','hard',true,true,'p508','Growing differences-55','Growing differences','Maths',true,0.055),
('p509','Number puzzles','medium',true,true,'p509','Change-38','Change','Maths',true,0.055),
('p510','Number puzzles','hard',false,true,'p510','Square difference-73','Square difference','Maths',true,0.055),
('p511','Number puzzles','easy',false,true,'p511','Addition-40','Addition','Maths',true,0.055),
('p512','Number puzzles','medium',true,true,'p512','Multiplication-256','Multiplication','Maths',true,0.055),
('p513','Number puzzles','hard',true,true,'p513','Discount-512','Discount','Maths',true,0.055),
('p514','Logic','medium',false,true,'p514','Arithmetic sequence-64','Arithmetic sequence','Maths',true,0.055),
('p515','Number puzzles','medium',false,true,'p515','Elapsed time-112','Elapsed time','Maths',true,0.055),
('p516','Logic','hard',true,true,'p516','Consecutive numbers-38','Consecutive numbers','Maths',true,0.055),
('p517','Number puzzles','easy',true,true,'p517','Subtraction-96','Subtraction','Maths',true,0.055),
('p518','Logic','hard',false,true,'p518','Growing differences-60','Growing differences','Maths',true,0.055),
('p519','Number puzzles','medium',false,true,'p519','Change-39','Change','Maths',true,0.055),
('p520','Number puzzles','hard',true,true,'p520','Square difference-75','Square difference','Maths',true,0.055),
('p521','Number puzzles','easy',true,true,'p521','Addition-42','Addition','Maths',true,0.055),
('p522','Number puzzles','medium',false,true,'p522','Multiplication-297','Multiplication','Maths',true,0.055),
('p523','Number puzzles','hard',false,true,'p523','Discount-495','Discount','Maths',true,0.055),
('p524','Logic','medium',true,true,'p524','Arithmetic sequence-69','Arithmetic sequence','Maths',true,0.055),
('p525','Number puzzles','medium',true,true,'p525','Elapsed time-115','Elapsed time','Maths',true,0.055),
('p526','Logic','hard',false,true,'p526','Consecutive numbers-39','Consecutive numbers','Maths',true,0.055),
('p527','Number puzzles','easy',true,true,'p527','Subtraction-99','Subtraction','Maths',true,0.055),
('p528','Logic','hard',true,true,'p528','Growing differences-65','Growing differences','Maths',true,0.055),
('p529','Number puzzles','medium',false,true,'p529','Change-40','Change','Maths',true,0.055),
('p530','Number puzzles','hard',false,true,'p530','Square difference-77','Square difference','Maths',true,0.055),
('p531','Number puzzles','easy',true,true,'p531','Addition-44','Addition','Maths',true,0.055),
('p532','Number puzzles','medium',true,true,'p532','Multiplication-340','Multiplication','Maths',true,0.055),
('p533','Number puzzles','hard',false,true,'p533','Discount-476','Discount','Maths',true,0.055),
('p534','Logic','medium',false,true,'p534','Arithmetic sequence-74','Arithmetic sequence','Maths',true,0.055),
('p535','Number puzzles','medium',true,true,'p535','Elapsed time-118','Elapsed time','Maths',true,0.055),
('p536','Logic','hard',true,true,'p536','Consecutive numbers-40','Consecutive numbers','Maths',true,0.055),
('p537','Number puzzles','easy',false,true,'p537','Subtraction-102','Subtraction','Maths',true,0.055),
('p538','Logic','hard',false,true,'p538','Growing differences-70','Growing differences','Maths',true,0.055),
('p539','Number puzzles','medium',true,true,'p539','Change-41','Change','Maths',true,0.055),
('p540','Number puzzles','hard',true,true,'p540','Square difference-79','Square difference','Maths',true,0.055),
('p541','Number puzzles','easy',false,true,'p541','Addition-38','Addition','Maths',true,0.055),
('p542','Number puzzles','medium',false,true,'p542','Multiplication-105','Multiplication','Maths',true,0.055),
('p543','Number puzzles','hard',true,true,'p543','Discount-455','Discount','Maths',true,0.055),
('p544','Logic','medium',true,true,'p544','Arithmetic sequence-47','Arithmetic sequence','Maths',true,0.055),
('p545','Number puzzles','medium',false,true,'p545','Elapsed time-121','Elapsed time','Maths',true,0.055),
('p546','Logic','hard',false,true,'p546','Consecutive numbers-41','Consecutive numbers','Maths',true,0.055),
('p547','Number puzzles','easy',true,true,'p547','Subtraction-105','Subtraction','Maths',true,0.055),
('p548','Logic','hard',false,true,'p548','Growing differences-75','Growing differences','Maths',true,0.055),
('p549','Number puzzles','medium',false,true,'p549','Change-42','Change','Maths',true,0.055),
('p550','Number puzzles','hard',true,true,'p550','Square difference-81','Square difference','Maths',true,0.055),
('p551','Number puzzles','easy',true,true,'p551','Addition-40','Addition','Maths',true,0.055),
('p552','Number puzzles','medium',false,true,'p552','Multiplication-144','Multiplication','Maths',true,0.055),
('p553','Number puzzles','hard',false,true,'p553','Discount-432','Discount','Maths',true,0.055),
('p554','Logic','medium',true,true,'p554','Arithmetic sequence-52','Arithmetic sequence','Maths',true,0.055),
('p555','Number puzzles','medium',true,true,'p555','Elapsed time-124','Elapsed time','Maths',true,0.055),
('p556','Logic','hard',false,true,'p556','Consecutive numbers-42','Consecutive numbers','Maths',true,0.055),
('p557','Number puzzles','easy',false,true,'p557','Subtraction-108','Subtraction','Maths',true,0.055),
('p558','Logic','hard',true,true,'p558','Growing differences-80','Growing differences','Maths',true,0.055),
('p559','Number puzzles','medium',true,true,'p559','Change-43','Change','Maths',true,0.055),
('p560','Number puzzles','hard',false,true,'p560','Square difference-83','Square difference','Maths',true,0.055),
('p561','Number puzzles','easy',false,true,'p561','Addition-42','Addition','Maths',true,0.055),
('p562','Number puzzles','medium',true,true,'p562','Multiplication-185','Multiplication','Maths',true,0.055),
('p563','Number puzzles','hard',true,true,'p563','Discount-407','Discount','Maths',true,0.055),
('p564','Logic','medium',false,true,'p564','Arithmetic sequence-57','Arithmetic sequence','Maths',true,0.055),
('p565','Number puzzles','medium',false,true,'p565','Elapsed time-127','Elapsed time','Maths',true,0.055),
('p566','Logic','hard',true,true,'p566','Consecutive numbers-43','Consecutive numbers','Maths',true,0.055),
('p567','Number puzzles','easy',true,true,'p567','Subtraction-111','Subtraction','Maths',true,0.055),
('p568','Logic','hard',false,true,'p568','Growing differences-85','Growing differences','Maths',true,0.055),
('p569','Number puzzles','medium',true,true,'p569','Change-44','Change','Maths',true,0.055),
('p570','Number puzzles','hard',true,true,'p570','Square difference-85','Square difference','Maths',true,0.055),
('p571','Number puzzles','easy',false,true,'p571','Addition-44','Addition','Maths',true,0.055),
('p572','Number puzzles','medium',false,true,'p572','Multiplication-228','Multiplication','Maths',true,0.055),
('p573','Number puzzles','hard',true,true,'p573','Discount-380','Discount','Maths',true,0.055),
('p574','Logic','medium',true,true,'p574','Arithmetic sequence-62','Arithmetic sequence','Maths',true,0.055),
('p575','Number puzzles','medium',false,true,'p575','Elapsed time-130','Elapsed time','Maths',true,0.055),
('p576','Logic','hard',false,true,'p576','Consecutive numbers-44','Consecutive numbers','Maths',true,0.055),
('p577','Number puzzles','easy',true,true,'p577','Subtraction-114','Subtraction','Maths',true,0.055),
('p578','Logic','hard',true,true,'p578','Growing differences-90','Growing differences','Maths',true,0.055),
('p579','Number puzzles','medium',false,true,'p579','Change-45','Change','Maths',true,0.055),
('p580','Number puzzles','hard',false,true,'p580','Square difference-87','Square difference','Maths',true,0.055),
('p581','Number puzzles','easy',true,true,'p581','Addition-46','Addition','Maths',true,0.055),
('p582','Number puzzles','medium',true,true,'p582','Multiplication-273','Multiplication','Maths',true,0.055),
('p583','Number puzzles','hard',false,true,'p583','Discount-702','Discount','Maths',true,0.055),
('p584','Logic','medium',false,true,'p584','Arithmetic sequence-67','Arithmetic sequence','Maths',true,0.055),
('p585','Number puzzles','medium',true,true,'p585','Elapsed time-133','Elapsed time','Maths',true,0.055),
('p586','Logic','hard',true,true,'p586','Consecutive numbers-45','Consecutive numbers','Maths',true,0.055),
('p587','Number puzzles','easy',false,true,'p587','Subtraction-117','Subtraction','Maths',true,0.055),
('p588','Logic','hard',true,true,'p588','Growing differences-59','Growing differences','Maths',true,0.055),
('p589','Number puzzles','medium',true,true,'p589','Change-46','Change','Maths',true,0.055),
('p590','Number puzzles','hard',false,true,'p590','Square difference-89','Square difference','Maths',true,0.055),
('p591','Number puzzles','easy',false,true,'p591','Addition-48','Addition','Maths',true,0.055),
('p592','Number puzzles','medium',true,true,'p592','Multiplication-320','Multiplication','Maths',true,0.055),
('p593','Number puzzles','hard',true,true,'p593','Discount-680','Discount','Maths',true,0.055),
('p594','Logic','medium',false,true,'p594','Arithmetic sequence-72','Arithmetic sequence','Maths',true,0.055),
('p595','Number puzzles','medium',false,true,'p595','Elapsed time-136','Elapsed time','Maths',true,0.055),
('p596','Logic','hard',true,true,'p596','Consecutive numbers-46','Consecutive numbers','Maths',true,0.055),
('p597','Number puzzles','easy',true,true,'p597','Subtraction-120','Subtraction','Maths',true,0.055),
('p598','Logic','hard',false,true,'p598','Growing differences-64','Growing differences','Maths',true,0.055),
('p599','Number puzzles','medium',false,true,'p599','Change-47','Change','Maths',true,0.055),
('p600','Number puzzles','hard',true,true,'p600','Square difference-91','Square difference','Maths',true,0.055),
('p601','Number puzzles','easy',true,true,'p601','Addition-50','Addition','Maths',true,0.055),
('p602','Number puzzles','medium',false,true,'p602','Multiplication-369','Multiplication','Maths',true,0.055),
('p603','Number puzzles','hard',false,true,'p603','Discount-656','Discount','Maths',true,0.055),
('p604','Logic','medium',true,true,'p604','Arithmetic sequence-77','Arithmetic sequence','Maths',true,0.055),
('p605','Number puzzles','medium',true,true,'p605','Elapsed time-139','Elapsed time','Maths',true,0.055),
('p606','Logic','hard',false,true,'p606','Consecutive numbers-47','Consecutive numbers','Maths',true,0.055),
('p607','Number puzzles','easy',false,true,'p607','Subtraction-123','Subtraction','Maths',true,0.055),
('p608','Logic','hard',true,true,'p608','Growing differences-69','Growing differences','Maths',true,0.055),
('p609','Number puzzles','medium',false,true,'p609','Change-48','Change','Maths',true,0.055),
('p610','Number puzzles','hard',false,true,'p610','Square difference-93','Square difference','Maths',true,0.055),
('p611','Number puzzles','easy',true,true,'p611','Addition-52','Addition','Maths',true,0.055),
('p612','Number puzzles','medium',true,true,'p612','Multiplication-420','Multiplication','Maths',true,0.055),
('p613','Number puzzles','hard',false,true,'p613','Discount-630','Discount','Maths',true,0.055),
('p614','Logic','medium',false,true,'p614','Arithmetic sequence-82','Arithmetic sequence','Maths',true,0.055),
('p615','Number puzzles','medium',true,true,'p615','Elapsed time-142','Elapsed time','Maths',true,0.055),
('p616','Logic','hard',true,true,'p616','Consecutive numbers-48','Consecutive numbers','Maths',true,0.055),
('p617','Number puzzles','easy',false,true,'p617','Subtraction-126','Subtraction','Maths',true,0.055),
('p618','Logic','hard',false,true,'p618','Growing differences-74','Growing differences','Maths',true,0.055),
('p619','Number puzzles','medium',true,true,'p619','Change-49','Change','Maths',true,0.055),
('p620','Number puzzles','hard',true,true,'p620','Square difference-95','Square difference','Maths',true,0.055),
('p621','Christmas','easy',false,true,'p621','Christmas arithmetic-8','Christmas arithmetic','Maths',true,0.055),
('p622','Christmas','medium',false,true,'p622','christmas','Christmas sharing','Maths',true,0.055),
('p623','Christmas','hard',true,true,'p623','Christmas discount-24','Christmas discount','Maths',true,0.055),
('p624','Christmas','easy',true,true,'p624','Christmas arithmetic-15','Christmas arithmetic','Maths',true,0.055),
('p625','Christmas','medium',false,true,'p625','christmas','Christmas sharing','Maths',true,0.055),
('p626','Christmas','hard',false,true,'p626','Christmas discount-45','Christmas discount','Maths',true,0.055),
('p627','Christmas','easy',true,true,'p627','Christmas arithmetic-24','Christmas arithmetic','Maths',true,0.055),
('p628','Christmas','medium',false,true,'p628','christmas','Christmas sharing','Maths',true,0.055),
('p629','Christmas','hard',false,true,'p629','Christmas discount-72','Christmas discount','Maths',true,0.055),
('p630','Christmas','easy',true,true,'p630','Christmas arithmetic-35','Christmas arithmetic','Maths',true,0.055),
('p631','Christmas','medium',true,true,'p631','christmas','Christmas sharing','Maths',true,0.055),
('p632','Christmas','hard',false,true,'p632','Christmas discount-105','Christmas discount','Maths',true,0.055),
('p633','Christmas','easy',false,true,'p633','Christmas arithmetic-16','Christmas arithmetic','Maths',true,0.055),
('p634','Christmas','medium',true,true,'p634','christmas','Christmas sharing','Maths',true,0.055),
('p635','Christmas','hard',true,true,'p635','Christmas discount-48','Christmas discount','Maths',true,0.055),
('p636','Christmas','easy',false,true,'p636','Christmas arithmetic-27','Christmas arithmetic','Maths',true,0.055),
('p637','Christmas','medium',false,true,'p637','christmas','Christmas sharing','Maths',true,0.055),
('p638','Christmas','hard',true,true,'p638','Christmas discount-81','Christmas discount','Maths',true,0.055),
('p639','Christmas','easy',true,true,'p639','Christmas arithmetic-40','Christmas arithmetic','Maths',true,0.055),
('p640','Christmas','medium',false,true,'p640','christmas','Christmas sharing','Maths',true,0.055),
('p641','Christmas','hard',false,true,'p641','Christmas discount-120','Christmas discount','Maths',true,0.055),
('p642','Christmas','easy',true,true,'p642','Christmas arithmetic-55','Christmas arithmetic','Maths',true,0.055),
('p643','Christmas','medium',true,true,'p643','christmas','Christmas sharing','Maths',true,0.055),
('p644','Christmas','hard',false,true,'p644','Christmas discount-165','Christmas discount','Maths',true,0.055),
('p645','Christmas','easy',false,true,'p645','Christmas arithmetic-24','Christmas arithmetic','Maths',true,0.055),
('p646','Christmas','medium',true,true,'p646','christmas','Christmas sharing','Maths',true,0.055),
('p647','Christmas','hard',true,true,'p647','Christmas discount-72','Christmas discount','Maths',true,0.055),
('p648','Christmas','easy',false,true,'p648','Christmas arithmetic-39','Christmas arithmetic','Maths',true,0.055),
('p649','Christmas','medium',true,true,'p649','christmas','Christmas sharing','Maths',true,0.055),
('p650','Christmas','hard',true,true,'p650','Christmas discount-117','Christmas discount','Maths',true,0.055),
('p651','Christmas','easy',false,true,'p651','Christmas arithmetic-56','Christmas arithmetic','Maths',true,0.055),
('p652','Christmas','medium',false,true,'p652','christmas','Christmas sharing','Maths',true,0.055),
('p653','Christmas','hard',true,true,'p653','Christmas discount-168','Christmas discount','Maths',true,0.055),
('p654','Christmas','easy',true,true,'p654','Christmas arithmetic-75','Christmas arithmetic','Maths',true,0.055),
('p655','Christmas','medium',false,true,'p655','christmas','Christmas sharing','Maths',true,0.055),
('p656','Christmas','hard',false,true,'p656','Christmas discount-225','Christmas discount','Maths',true,0.055),
('p657','Christmas','easy',true,true,'p657','Christmas arithmetic-32','Christmas arithmetic','Maths',true,0.055),
('p658','Christmas','medium',true,true,'p658','christmas','Christmas sharing','Maths',true,0.055),
('p659','Christmas','hard',false,true,'p659','Christmas discount-96','Christmas discount','Maths',true,0.055),
('p660','Christmas','easy',false,true,'p660','Christmas arithmetic-51','Christmas arithmetic','Maths',true,0.055),
('p661','Christmas','medium',true,true,'p661','christmas','Christmas sharing','Maths',true,0.055),
('p662','Christmas','hard',true,true,'p662','Christmas discount-153','Christmas discount','Maths',true,0.055),
('p663','Christmas','easy',false,true,'p663','Christmas arithmetic-72','Christmas arithmetic','Maths',true,0.055),
('p664','Christmas','medium',false,true,'p664','christmas','Christmas sharing','Maths',true,0.055),
('p665','Christmas','hard',true,true,'p665','Christmas discount-216','Christmas discount','Maths',true,0.055),
('p666','Christmas','easy',true,true,'p666','Christmas arithmetic-95','Christmas arithmetic','Maths',true,0.055),
('p667','Christmas','medium',false,true,'p667','christmas','Christmas sharing','Maths',true,0.055),
('p668','Christmas','hard',false,true,'p668','Christmas discount-285','Christmas discount','Maths',true,0.055),
('p669','Christmas','easy',true,true,'p669','Christmas arithmetic-40','Christmas arithmetic','Maths',true,0.055),
('p670','Christmas','medium',false,true,'p670','christmas','Christmas sharing','Maths',true,0.055),
('p671','Christmas','hard',false,true,'p671','Christmas discount-120','Christmas discount','Maths',true,0.055),
('p672','Christmas','easy',true,true,'p672','Christmas arithmetic-63','Christmas arithmetic','Maths',true,0.055),
('p673','Christmas','medium',true,true,'p673','christmas','Christmas sharing','Maths',true,0.055),
('p674','Christmas','hard',false,true,'p674','Christmas discount-189','Christmas discount','Maths',true,0.055),
('p675','Christmas','easy',false,true,'p675','Christmas arithmetic-88','Christmas arithmetic','Maths',true,0.055),
('p676','Christmas','medium',true,true,'p676','christmas','Christmas sharing','Maths',true,0.055),
('p677','Christmas','hard',true,true,'p677','Christmas discount-264','Christmas discount','Maths',true,0.055),
('p678','Christmas','easy',false,true,'p678','Christmas arithmetic-115','Christmas arithmetic','Maths',true,0.055),
('p679','Christmas','medium',false,true,'p679','christmas','Christmas sharing','Maths',true,0.055),
('p680','Christmas','hard',true,true,'p680','Christmas discount-345','Christmas discount','Maths',true,0.055),
('p681','Christmas','easy',true,true,'p681','Christmas arithmetic-48','Christmas arithmetic','Maths',true,0.055),
('p682','Christmas','medium',false,true,'p682','christmas','Christmas sharing','Maths',true,0.055),
('p683','Christmas','hard',false,true,'p683','Christmas discount-144','Christmas discount','Maths',true,0.055),
('p684','Christmas','easy',true,true,'p684','Christmas arithmetic-75','Christmas arithmetic','Maths',true,0.055),
('p685','Christmas','medium',true,true,'p685','christmas','Christmas sharing','Maths',true,0.055),
('p686','Christmas','hard',false,true,'p686','Christmas discount-225','Christmas discount','Maths',true,0.055),
('p687','Christmas','easy',false,true,'p687','Christmas arithmetic-104','Christmas arithmetic','Maths',true,0.055),
('p688','Christmas','medium',true,true,'p688','christmas','Christmas sharing','Maths',true,0.055),
('p689','Christmas','hard',false,true,'p689','Christmas discount-312','Christmas discount','Maths',true,0.055),
('p690','Christmas','easy',false,true,'p690','Christmas arithmetic-135','Christmas arithmetic','Maths',true,0.055),
('p691','Christmas','medium',true,true,'p691','christmas','Christmas sharing','Maths',true,0.055),
('p692','Christmas','hard',true,true,'p692','Christmas discount-405','Christmas discount','Maths',true,0.055),
('p693','Christmas','easy',false,true,'p693','Christmas arithmetic-56','Christmas arithmetic','Maths',true,0.055),
('p694','Christmas','medium',false,true,'p694','christmas','Christmas sharing','Maths',true,0.055),
('p695','Christmas','hard',true,true,'p695','Christmas discount-168','Christmas discount','Maths',true,0.055),
('p696','Christmas','easy',true,true,'p696','Christmas arithmetic-87','Christmas arithmetic','Maths',true,0.055),
('p697','Christmas','medium',false,true,'p697','christmas','Christmas sharing','Maths',true,0.055),
('p698','Christmas','hard',false,true,'p698','Christmas discount-261','Christmas discount','Maths',true,0.055),
('p699','Christmas','easy',true,true,'p699','Christmas arithmetic-120','Christmas arithmetic','Maths',true,0.055),
('p700','Christmas','medium',true,true,'p700','christmas','Christmas sharing','Maths',true,0.055),
('p701','Christmas','hard',false,true,'p701','Christmas discount-360','Christmas discount','Maths',true,0.055),
('p702','Christmas','easy',false,true,'p702','Christmas arithmetic-155','Christmas arithmetic','Maths',true,0.055),
('p703','Christmas','medium',true,true,'p703','christmas','Christmas sharing','Maths',true,0.055),
('p704','Christmas','hard',true,true,'p704','Christmas discount-465','Christmas discount','Maths',true,0.055),
('p705','Christmas','easy',false,true,'p705','Christmas arithmetic-64','Christmas arithmetic','Maths',true,0.055),
('p706','Christmas','medium',false,true,'p706','christmas','Christmas sharing','Maths',true,0.055),
('p707','Christmas','hard',true,true,'p707','Christmas discount-192','Christmas discount','Maths',true,0.055),
('p708','Christmas','easy',true,true,'p708','Christmas arithmetic-99','Christmas arithmetic','Maths',true,0.055),
('p709','Christmas','medium',false,true,'p709','christmas','Christmas sharing','Maths',true,0.055),
('p710','Christmas','hard',true,true,'p710','Christmas discount-297','Christmas discount','Maths',true,0.055),
('Sport-0','Sport','easy',true,true,'Sport-0','football','sports','Sport',false,0.06),
('Sport-1','Sport','easy',true,true,'Sport-1','badminton','sports','Sport',false,0.06),
('Sport-2','Sport','easy',false,true,'Sport-2','cricket','sports','Sport',false,0.06),
('Sport-3','Sport','easy',false,true,'Sport-3','olympic','other','Sport',false,0.06),
('Sport-4','Sport','easy',true,true,'Sport-4','love','sports','Sport',false,0.06),
('Sport-5','Sport','easy',false,true,'Sport-5','tennis','sports','Sport',false,0.06),
('Sport-6','Sport','medium',true,true,'Sport-6','rugby','sports','Sport',false,0.06),
('Sport-7','Sport','medium',false,true,'Sport-7','golf','animals','Sport',false,0.06),
('Sport-8','Sport','medium',true,true,'Sport-8','snooker','sports','Sport',false,0.06),
('Sport-9','Sport','medium',false,true,'Sport-9','olympic','other','Sport',false,0.06),
('Sport-10','Sport','medium',false,true,'Sport-10','cricket','sports','Sport',false,0.06),
('Sport-11','Sport','medium',true,true,'Sport-11','olympic','flags','Sport',false,0.06),
('Sport-12','Sport','hard',true,true,'Sport-12','other-7','other','Sport',false,0.06),
('Sport-13','Sport','hard',false,true,'Sport-13','snooker','sports','Sport',false,0.06),
('Sport-14','Sport','hard',false,true,'Sport-14','turkey','other','Sport',false,0.06),
('Sport-15','Sport','hard',true,true,'Sport-15','other-422','other','Sport',false,0.06),
('Sport-16','Sport','hard',true,true,'Sport-16','epee','other','Sport',false,0.06),
('Sport-17','Sport','hard',false,true,'Sport-17','cricket','sports','Sport',false,0.06),
('Sport-18','Sport','easy',true,true,'Sport-18','sports-18','sports','Sport',false,0.06),
('Sport-19','Sport','easy',true,true,'Sport-19','ice hockey','sports','Sport',false,0.06),
('Sport-20','Sport','medium',true,true,'Sport-20','other-180','other','Sport',false,0.06),
('Sport-21','Sport','medium',true,true,'Sport-21','gymnastics','sports','Sport',false,0.06),
('Sport-22','Sport','medium',true,true,'Sport-22','tenpin bowling','sports','Sport',false,0.06),
('Sport-23','Sport','hard',true,false,'Sport-13','snooker','sports','Sport',false,0.06),
('Sport-24','Sport','hard',true,true,'Sport-24','cricket','sports','Sport',false,0.06),
('Sport-25','Sport','medium',true,true,'Sport-25','other-262','other','Sport',false,0.06),
('Sport-26','Sport','easy',true,true,'Sport-26','rugby','sports','Sport',false,0.06),
('Sport-27','Sport','hard',true,true,'Sport-27','foil','other','Sport',false,0.06),
('Sport-28','Sport','easy',true,true,'Sport-28','baseball','sports','Sport',false,0.06),
('Sport-29','Sport','medium',true,true,'Sport-29','deuce','sports','Sport',false,0.06),
('Sport-30','Sport','medium',true,true,'Sport-30','disc golf','sports','Sport',false,0.06),
('Sport-31','Sport','medium',true,true,'Sport-31','football','sports','Sport',false,0.06),
('Sport-32','Sport','medium',true,true,'Sport-32','cricket','sports','Sport',false,0.06),
('Sport-33','Sport','hard',true,true,'Sport-33','butterfly','other','Sport',false,0.06),
('Sport-34','Sport','hard',true,true,'Sport-34','javelin','other','Sport',false,0.06),
('Sport-35','Sport','hard',true,true,'Sport-35','rugby union','sports','Sport',false,0.06),
('Geography-0','Geography','easy',true,true,'Geography-0','rome','capital','Geography',false,0.06),
('Geography-1','Geography','easy',false,true,'Geography-1','africa','other','Geography',false,0.06),
('Geography-2','Geography','easy',true,true,'Geography-2','atlantic','water','Geography',false,0.06),
('Geography-3','Geography','easy',false,true,'Geography-3','edinburgh','capital','Geography',false,0.06),
('Geography-4','Geography','easy',true,true,'Geography-4','italy','shapes','Geography',false,0.06),
('Geography-5','Geography','easy',false,true,'Geography-5','brazil','other','Geography',false,0.06),
('Geography-6','Geography','medium',true,true,'Geography-6','canberra','capital','Geography',false,0.06),
('Geography-7','Geography','medium',false,true,'Geography-7','seine','water','Geography',false,0.06),
('Geography-8','Geography','medium',true,true,'Geography-8','portugal','capital','Geography',false,0.06),
('Geography-9','Geography','medium',false,true,'Geography-9','pyrenees','mountains','Geography',false,0.06),
('Geography-10','Geography','medium',true,true,'Geography-10','bern','capital','Geography',false,0.06),
('Geography-11','Geography','medium',false,true,'Geography-11','poland','cities','Geography',false,0.06),
('Geography-12','Geography','hard',true,true,'Geography-12','helsinki','capital','Geography',false,0.06),
('Geography-13','Geography','hard',false,true,'Geography-13','strait of gibraltar','other','Geography',false,0.06),
('Geography-14','Geography','hard',true,true,'Geography-14','south africa','other','Geography',false,0.06),
('Geography-15','Geography','hard',false,true,'Geography-15','ljubljana','capital','Geography',false,0.06),
('Geography-16','Geography','hard',true,true,'Geography-16','adriatic','water','Geography',false,0.06),
('Geography-17','Geography','hard',false,true,'Geography-17','tallinn','capital','Geography',false,0.06),
('Geography-18','Geography','easy',true,false,'p105','barcelona','cities','Geography',false,0.06),
('Geography-19','Geography','easy',true,false,'Geography-2','atlantic','water','Geography',false,0.06),
('Geography-20','Geography','easy',true,true,'Geography-20','canada','flags','Geography',false,0.06),
('Geography-21','Geography','medium',true,true,'Geography-21','oslo','capital','Geography',false,0.06),
('Geography-22','Geography','medium',true,true,'Geography-22','morocco','cities','Geography',false,0.06),
('Geography-23','Geography','medium',true,true,'Geography-23','austria','cities','Geography',false,0.06),
('Geography-24','Geography','hard',true,true,'Geography-24','slovenia','capital','Geography',false,0.06),
('Geography-25','Geography','hard',true,false,'p110','new zealand','capital','Geography',false,0.06),
('Geography-26','Geography','medium',true,true,'Geography-26','danube','water','Geography',false,0.06),
('Geography-27','Geography','easy',true,true,'Geography-27','africa','other','Geography',false,0.06),
('Geography-28','Geography','medium',true,true,'Geography-28','italy','cities','Geography',false,0.06),
('Geography-29','Geography','hard',true,true,'Geography-29','portugal','cities','Geography',false,0.06),
('Geography-30','Geography','easy',true,true,'Geography-30','cardiff','capital','Geography',false,0.06),
('Geography-31','Geography','easy',true,true,'Geography-31','scotland','cities','Geography',false,0.06),
('Geography-32','Geography','medium',true,true,'Geography-32','nile','water','Geography',false,0.06),
('Geography-33','Geography','medium',true,true,'Geography-33','japan','other','Geography',false,0.06),
('Geography-34','Geography','medium',true,true,'Geography-34','helsinki','capital','Geography',false,0.06),
('Geography-35','Geography','medium',true,true,'Geography-35','indian ocean','water','Geography',false,0.06),
('Geography-36','Geography','hard',true,true,'Geography-36','pyrenees','mountains','Geography',false,0.06),
('Geography-37','Geography','hard',true,true,'Geography-37','jordan','capital','Geography',false,0.06),
('Music-0','Music','easy',true,true,'Music-0','guitar','music','Music',false,0.06),
('Music-1','Music','easy',false,true,'Music-1','quartet','other','Music',false,0.06),
('Music-2','Music','easy',true,true,'Music-2','violin','music','Music',false,0.06),
('Music-3','Music','easy',false,true,'Music-3','beatles','music','Music',false,0.06),
('Music-4','Music','easy',true,false,'p97','piano','music','Music',false,0.06),
('Music-5','Music','easy',false,true,'Music-5','michael jackson','people','Music',false,0.06),
('Music-6','Music','medium',true,true,'Music-6','queen','music','Music',false,0.06),
('Music-7','Music','medium',false,true,'Music-7','bass','other','Music',false,0.06),
('Music-8','Music','medium',true,true,'Music-8','vivaldi','water','Music',false,0.06),
('Music-9','Music','medium',false,true,'Music-9','adele','people','Music',false,0.06),
('Music-10','Music','medium',true,true,'Music-10','crescendo','other','Music',false,0.06),
('Music-11','Music','medium',false,true,'Music-11','flute','music','Music',false,0.06),
('Music-12','Music','hard',true,true,'Music-12','mozart','people','Music',false,0.06),
('Music-13','Music','hard',false,true,'Music-13','duet','other','Music',false,0.06),
('Music-14','Music','hard',true,true,'Music-14','holst','people','Music',false,0.06),
('Music-15','Music','hard',false,true,'Music-15','presto','other','Music',false,0.06),
('Music-16','Music','hard',true,true,'Music-16','cello','music','Music',false,0.06),
('Music-17','Music','hard',false,true,'Music-17','octave','other','Music',false,0.06),
('Music-18','Music','easy',true,false,'p97','piano','music','Music',false,0.06),
('Music-19','Music','easy',true,false,'Music-3','beatles','music','Music',false,0.06),
('Music-20','Music','medium',true,true,'Music-20','elton john','people','Music',false,0.06),
('Music-21','Music','medium',true,true,'Music-21','organ','music','Music',false,0.06),
('Music-22','Music','medium',true,false,'Music-8','vivaldi','water','Music',false,0.06),
('Music-23','Music','hard',true,false,'Music-5','michael jackson','people','Music',false,0.06),
('Music-24','Music','hard',true,false,'Music-12','mozart','people','Music',false,0.06),
('Music-25','Music','medium',true,true,'Music-25','queen','music','Music',false,0.06),
('Music-26','Music','easy',true,true,'Music-26','conductor','people','Music',false,0.06),
('Music-27','Music','hard',true,true,'Music-27','other-6','other','Music',false,0.06),
('Music-28','Music','easy',true,true,'Music-28','harp','music','Music',false,0.06),
('Music-29','Music','easy',true,true,'Music-29','woodwind','music','Music',false,0.06),
('Music-30','Music','medium',true,true,'Music-30','oasis','music','Music',false,0.06),
('Music-31','Music','medium',true,true,'Music-31','tchaikovsky','water','Music',false,0.06),
('Music-32','Music','medium',true,true,'Music-32','cats','films','Music',false,0.06),
('Music-33','Music','medium',true,true,'Music-33','coldplay','music','Music',false,0.06),
('Music-34','Music','hard',true,false,'Music-14','gustav holst','people','Music',false,0.06),
('Music-35','Music','hard',true,true,'Music-35','crescendo','other','Music',false,0.06),
('Music-36','Music','hard',true,true,'Music-36','oboe','music','Music',false,0.06),
('Film-0','Film','easy',true,true,'Film-0','toy story','other','Film',false,0.06),
('Film-1','Film','easy',false,true,'Film-1','lion king','films','Film',false,0.06),
('Film-2','Film','easy',true,false,'p54','frozen','other','Film',false,0.06),
('Film-3','Film','easy',false,true,'Film-3','clownfish','animals','Film',false,0.06),
('Film-4','Film','easy',false,true,'Film-4','harry potter','films','Film',false,0.06),
('Film-5','Film','easy',true,true,'Film-5','james bond','other','Film',false,0.06),
('Film-6','Film','medium',true,true,'Film-6','spielberg','people','Film',false,0.06),
('Film-7','Film','medium',false,true,'Film-7','parr','other','Film',false,0.06),
('Film-8','Film','medium',true,true,'Film-8','back to the future','films','Film',false,0.06),
('Film-9','Film','medium',false,true,'Film-9','ogre','other','Film',false,0.06),
('Film-10','Film','medium',true,true,'Film-10','harrison ford','people','Film',false,0.06),
('Film-11','Film','medium',false,true,'Film-11','titanic','other','Film',false,0.06),
('Film-12','Film','hard',true,true,'Film-12','peter jackson','people','Film',false,0.06),
('Film-13','Film','hard',false,true,'Film-13','hal','other','Film',false,0.06),
('Film-14','Film','hard',true,true,'Film-14','ian mckellen','people','Film',false,0.06),
('Film-15','Film','hard',false,true,'Film-15','anderson','people','Film',false,0.06),
('Film-16','Film','hard',true,true,'Film-16','jaws','films','Film',false,0.06),
('Film-17','Film','hard',false,true,'Film-17','frozen','other','Film',false,0.06),
('Film-18','Film','easy',true,true,'Film-18','toy story','films','Film',false,0.06),
('Film-19','Film','easy',true,true,'Film-19','mufasa','other','Film',false,0.06),
('Film-20','Film','medium',true,true,'Film-20','wizard of oz','films','Film',false,0.06),
('Film-21','Film','medium',true,true,'Film-21','tom hanks','people','Film',false,0.06),
('Film-22','Film','medium',true,true,'Film-22','sherlock holmes','plants','Film',false,0.06),
('Film-23','Film','hard',true,true,'Film-23','ridley scott','people','Film',false,0.06),
('Film-24','Film','hard',true,true,'Film-24','toy story','people','Film',false,0.06),
('Film-25','Film','medium',true,true,'Film-25','back to the future','cities','Film',false,0.06),
('Film-26','Film','easy',true,true,'Film-26','mary poppins','films','Film',false,0.06),
('Film-27','Film','hard',true,true,'Film-27','citizen kane','films','Film',false,0.06),
('Film-28','Film','easy',true,true,'Film-28','finding nemo','water','Film',false,0.06),
('Film-29','Film','easy',true,true,'Film-29','aladdin','films','Film',false,0.06),
('Film-30','Film','medium',true,true,'Film-30','jurassic park','films','Film',false,0.06),
('Film-31','Film','medium',true,true,'Film-31','parr','films','Film',false,0.06),
('Film-32','Film','medium',true,true,'Film-32','harry potter','films','Film',false,0.06),
('Film-33','Film','medium',true,true,'Film-33','black panther','films','Film',false,0.06),
('Film-34','Film','hard',true,true,'Film-34','matrix','films','Film',false,0.06),
('Film-35','Film','hard',true,true,'Film-35','steven spielberg','people','Film',false,0.06),
('Film-36','Film','hard',true,true,'Film-36','shawshank redemption','films','Film',false,0.06),
('Film-37','Film','hard',true,true,'Film-37','knives out','films','Film',false,0.06),
('General knowledge-0','General knowledge','easy',true,true,'General knowledge-0','red','flags','General knowledge',false,0.4),
('General knowledge-1','General knowledge','easy',true,true,'General knowledge-1','shapes-6','shapes','General knowledge',false,0.4),
('General knowledge-2','General knowledge','easy',true,false,'Music-2','violin','music','General knowledge',false,0.4),
('General knowledge-3','General knowledge','medium',true,true,'General knowledge-3','palindrome','language','General knowledge',false,0.4),
('General knowledge-4','General knowledge','medium',true,true,'General knowledge-4','arabic','language','General knowledge',false,0.4),
('General knowledge-5','General knowledge','easy',true,true,'General knowledge-5','october','dates','General knowledge',false,0.4),
('General knowledge-6','General knowledge','medium',true,true,'General knowledge-6','other-c','other','General knowledge',false,0.4),
('General knowledge-7','General knowledge','hard',true,true,'General knowledge-7','other-64','other','General knowledge',false,0.4),
('General knowledge-8','General knowledge','medium',true,true,'General knowledge-8','trio','other','General knowledge',false,0.4),
('General knowledge-9','General knowledge','medium',true,true,'General knowledge-9','alpha','language','General knowledge',false,0.4),
('General knowledge-10','General knowledge','easy',true,true,'General knowledge-10','other-150','other','Maths',true,0.055),
('General knowledge-11','General knowledge','hard',true,true,'General knowledge-11','silver','other','General knowledge',false,0.4),
('General knowledge-12','General knowledge','easy',true,true,'General knowledge-12','glass','other','General knowledge',false,0.4),
('General knowledge-13','General knowledge','easy',true,true,'General knowledge-13','thermometer','tools','General knowledge',false,0.4),
('General knowledge-14','General knowledge','easy',true,true,'General knowledge-14','iron','other','General knowledge',false,0.4),
('General knowledge-15','General knowledge','easy',true,true,'General knowledge-15','rooster','animals','General knowledge',false,0.4),
('General knowledge-16','General knowledge','easy',true,true,'General knowledge-16','purple','other','General knowledge',false,0.4),
('General knowledge-17','General knowledge','easy',true,true,'General knowledge-17','octagon','shapes','General knowledge',false,0.4),
('General knowledge-18','General knowledge','easy',true,true,'General knowledge-18','language-p','language','General knowledge',false,0.4),
('General knowledge-19','General knowledge','easy',true,true,'General knowledge-19','atlas','other','General knowledge',false,0.4),
('General knowledge-20','General knowledge','easy',true,true,'General knowledge-20','honey','other','General knowledge',false,0.4),
('General knowledge-21','General knowledge','easy',true,true,'General knowledge-21','compass','music','General knowledge',false,0.4),
('General knowledge-22','General knowledge','easy',true,true,'General knowledge-22','opaque','other','General knowledge',false,0.4),
('General knowledge-23','General knowledge','easy',true,true,'General knowledge-23','silk','other','General knowledge',false,0.4),
('General knowledge-24','General knowledge','easy',true,true,'General knowledge-24','dentist','people','General knowledge',false,0.4),
('General knowledge-25','General knowledge','easy',true,true,'General knowledge-25','second hand','other','General knowledge',false,0.4),
('General knowledge-26','General knowledge','easy',true,true,'General knowledge-26','question mark','other','General knowledge',false,0.4),
('General knowledge-27','General knowledge','easy',true,true,'General knowledge-27','queen','other','General knowledge',false,0.4),
('General knowledge-28','General knowledge','easy',true,true,'General knowledge-28','pencil','tools','General knowledge',false,0.4),
('General knowledge-29','General knowledge','easy',true,true,'General knowledge-29','trunk','plants','General knowledge',false,0.4),
('General knowledge-30','General knowledge','easy',true,true,'General knowledge-30','cork','other','General knowledge',false,0.4),
('General knowledge-31','General knowledge','easy',true,true,'General knowledge-31','language-v','language','General knowledge',false,0.4),
('General knowledge-32','General knowledge','medium',true,true,'General knowledge-32','meteorologist','people','General knowledge',false,0.4),
('General knowledge-33','General knowledge','medium',true,true,'General knowledge-33','french','language','General knowledge',false,0.4),
('General knowledge-34','General knowledge','medium',true,true,'General knowledge-34','anagram','language','General knowledge',false,0.4),
('General knowledge-35','General knowledge','medium',true,true,'General knowledge-35','architect','other','General knowledge',false,0.4),
('General knowledge-36','General knowledge','medium',true,true,'General knowledge-36','do it yourself','other','General knowledge',false,0.4),
('General knowledge-37','General knowledge','medium',true,true,'General knowledge-37','antonym','language','General knowledge',false,0.4),
('General knowledge-38','General knowledge','medium',true,true,'General knowledge-38','stainless steel','other','General knowledge',false,0.4),
('General knowledge-39','General knowledge','medium',true,true,'General knowledge-39','numismatics','other','General knowledge',false,0.4),
('General knowledge-40','General knowledge','medium',true,true,'General knowledge-40','barometer','tools','General knowledge',false,0.4),
('General knowledge-41','General knowledge','medium',true,true,'General knowledge-41','thesaurus','language','General knowledge',false,0.4),
('General knowledge-42','General knowledge','medium',true,true,'General knowledge-42','origami','shapes','General knowledge',false,0.4),
('General knowledge-43','General knowledge','medium',true,true,'General knowledge-43','cobbler','people','General knowledge',false,0.4),
('General knowledge-44','General knowledge','medium',true,true,'General knowledge-44','diamond','other','General knowledge',false,0.4),
('General knowledge-45','General knowledge','medium',true,true,'General knowledge-45','braille cell','films','General knowledge',false,0.4),
('General knowledge-46','General knowledge','medium',true,true,'General knowledge-46','navigator','people','General knowledge',false,0.4),
('General knowledge-47','General knowledge','medium',true,true,'General knowledge-47','copper','other','General knowledge',false,0.4),
('General knowledge-48','General knowledge','medium',true,true,'General knowledge-48','cumulonimbus','other','General knowledge',false,0.4),
('General knowledge-49','General knowledge','medium',true,true,'General knowledge-49','palaeontology','other','General knowledge',false,0.4),
('General knowledge-50','General knowledge','medium',true,true,'General knowledge-50','aerial photograph','language','General knowledge',false,0.4),
('General knowledge-51','General knowledge','medium',true,true,'General knowledge-51','homophone','physics','General knowledge',false,0.4),
('General knowledge-52','General knowledge','medium',true,true,'General knowledge-52','playwright','people','General knowledge',false,0.4),
('General knowledge-53','General knowledge','medium',true,true,'General knowledge-53','drum','other','General knowledge',false,0.4),
('General knowledge-54','General knowledge','medium',true,true,'General knowledge-54','glider','other','General knowledge',false,0.4),
('General knowledge-55','General knowledge','hard',true,true,'General knowledge-55','cooper','people','General knowledge',false,0.4),
('General knowledge-56','General knowledge','hard',true,true,'General knowledge-56','brazil','other','General knowledge',false,0.4),
('General knowledge-57','General knowledge','hard',true,true,'General knowledge-57','surveying instrument','music','General knowledge',false,0.4),
('General knowledge-58','General knowledge','hard',true,true,'General knowledge-58','individual book edition','language','General knowledge',false,0.4),
('General knowledge-59','General knowledge','hard',true,true,'General knowledge-59','mirage','other','General knowledge',false,0.4),
('General knowledge-60','General knowledge','hard',true,true,'General knowledge-60','rubber','cities','General knowledge',false,0.4),
('General knowledge-61','General knowledge','hard',true,true,'General knowledge-61','weaving','other','General knowledge',false,0.4),
('General knowledge-62','General knowledge','hard',true,true,'General knowledge-62','mosaic','other','General knowledge',false,0.4),
('General knowledge-63','General knowledge','hard',true,true,'General knowledge-63','philately','other','General knowledge',false,0.4),
('General knowledge-64','General knowledge','hard',true,true,'General knowledge-64','geometry','shapes','General knowledge',false,0.4),
('General knowledge-65','General knowledge','hard',true,true,'General knowledge-65','phoneme','physics','General knowledge',false,0.4),
('General knowledge-66','General knowledge','hard',true,true,'General knowledge-66','galvanising','other','General knowledge',false,0.4),
('General knowledge-67','General knowledge','hard',true,true,'General knowledge-67','calligraphy','other','General knowledge',false,0.4),
('General knowledge-68','General knowledge','hard',true,true,'General knowledge-68','anemometer','music','General knowledge',false,0.4),
('General knowledge-69','General knowledge','hard',true,true,'General knowledge-69','convex lens','physics','General knowledge',false,0.4),
('General knowledge-70','General knowledge','hard',true,true,'General knowledge-70','autobiography','other','General knowledge',false,0.4),
('General knowledge-71','General knowledge','hard',true,true,'General knowledge-71','terracotta','other','General knowledge',false,0.4),
('General knowledge-72','General knowledge','hard',true,true,'General knowledge-72','cube','shapes','General knowledge',false,0.4),
('General knowledge-73','General knowledge','hard',true,true,'General knowledge-73','onomatopoeia','physics','General knowledge',false,0.4),
('General knowledge-74','General knowledge','hard',true,true,'General knowledge-74','echo sounder','water','General knowledge',false,0.4),
('Science-0','Science','easy',true,true,'Science-0','mercury','physics','Science',false,0.06),
('Science-1','Science','easy',true,true,'Science-1','oxygen','chemistry','Science',false,0.06),
('Science-2','Science','easy',true,true,'Science-2','gravity','physics','Science',false,0.06),
('Science-3','Science','medium',true,true,'Science-3','chemistry-na','chemistry','Science',false,0.06),
('Science-4','Science','medium',true,true,'Science-4','heart','other','Science',false,0.06),
('Science-5','Science','medium',true,false,'p102','other-206','other','Science',false,0.06),
('Science-6','Science','hard',true,false,'p117','ampere','physics','Science',false,0.06),
('Science-7','Science','hard',true,true,'Science-7','moon','physics','Science',false,0.06),
('Science-8','Science','medium',true,true,'Science-8','jupiter','physics','Science',false,0.06),
('Science-9','Science','easy',true,false,'p98','frozen','other','Science',false,0.06),
('Science-10','Science','medium',true,false,'p113','photosynthesis','plants','Science',false,0.06),
('Science-11','Science','hard',true,true,'Science-11','chemistry-k','chemistry','Science',false,0.06),
('Science-12','Science','easy',true,true,'Science-12','iris','other','Science',false,0.06),
('Science-13','Science','easy',true,true,'Science-13','solid','chemistry','Science',false,0.06),
('Science-14','Science','medium',true,true,'Science-14','carbon','chemistry','Science',false,0.06),
('Science-15','Science','medium',true,true,'Science-15','friction','physics','Science',false,0.06),
('Science-16','Science','medium',true,true,'Science-16','kidney','other','Science',false,0.06),
('Science-17','Science','medium',true,true,'Science-17','condensation','chemistry','Science',false,0.06),
('Science-18','Science','hard',true,true,'Science-18','nucleus','other','Science',false,0.06),
('Science-19','Science','hard',true,true,'Science-19','mercury','chemistry','Science',false,0.06),
('Science-20','Science','hard',true,true,'Science-20','deoxyribonucleic acid','other','Science',false,0.06),
('Science-21','Science','hard',true,true,'Science-21','mohorovii discontinuity','other','Science',false,0.06),
('Nature-0','Nature','easy',true,false,'p99','zebra','animals','Nature',false,0.06),
('Nature-1','Nature','easy',true,true,'Nature-1','tadpole','animals','Nature',false,0.06),
('Nature-2','Nature','easy',true,false,'p92','spider','other','Nature',false,0.06),
('Nature-3','Nature','medium',true,false,'p95','african elephant','animals','Nature',false,0.06),
('Nature-4','Nature','medium',true,true,'Nature-4','hummingbird','animals','Nature',false,0.06),
('Nature-5','Nature','medium',true,true,'Nature-5','herbivores','animals','Nature',false,0.06),
('Nature-6','Nature','hard',true,true,'Nature-6','platypus','animals','Nature',false,0.06),
('Nature-7','Nature','hard',true,true,'Nature-7','salamander','animals','Nature',false,0.06),
('Nature-8','Nature','medium',true,true,'Nature-8','whale','animals','Nature',false,0.06),
('Nature-9','Nature','easy',true,true,'Nature-9','sheep','animals','Nature',false,0.06),
('Nature-10','Nature','medium',true,true,'Nature-10','bamboo','animals','Nature',false,0.06),
('Nature-11','Nature','hard',true,true,'Nature-11','chlorophyll','other','Nature',false,0.06),
('Nature-12','Nature','easy',true,true,'Nature-12','beaver','water','Nature',false,0.06),
('Nature-13','Nature','easy',true,true,'Nature-13','joey','other','Nature',false,0.06),
('Nature-14','Nature','easy',true,true,'Nature-14','giraffe','animals','Nature',false,0.06),
('Nature-15','Nature','medium',true,true,'Nature-15','lizard','animals','Nature',false,0.06),
('Nature-16','Nature','medium',true,true,'Nature-16','exoskeleton','other','Nature',false,0.06),
('Nature-17','Nature','medium',true,true,'Nature-17','stork','animals','Nature',false,0.06),
('Nature-18','Nature','hard',true,true,'Nature-18','cephalopods','animals','Nature',false,0.06),
('Nature-19','Nature','hard',true,true,'Nature-19','metamorphosis','animals','Nature',false,0.06),
('Nature-20','Nature','hard',true,true,'Nature-20','oak','plants','Nature',false,0.06),
('Nature-21','Nature','hard',true,true,'Nature-21','marine mammal','animals','Nature',false,0.06),
('Food & drink-0','Food & drink','easy',true,true,'Food & drink-0','avocado','plants','Food & drink',false,0.06),
('Food & drink-1','Food & drink','easy',true,true,'Food & drink-1','maize','other','Food & drink',false,0.06),
('Food & drink-2','Food & drink','easy',true,true,'Food & drink-2','yellow','other','Food & drink',false,0.06),
('Food & drink-3','Food & drink','medium',true,true,'Food & drink-3','spain','food','Food & drink',false,0.06),
('Food & drink-4','Food & drink','medium',true,true,'Food & drink-4','choux','food','Food & drink',false,0.06),
('Food & drink-5','Food & drink','medium',true,true,'Food & drink-5','turmeric','food','Food & drink',false,0.06),
('Food & drink-6','Food & drink','hard',true,true,'Food & drink-6','chickpeas','food','Food & drink',false,0.06),
('Food & drink-7','Food & drink','hard',true,true,'Food & drink-7','feta','food','Food & drink',false,0.06),
('Food & drink-8','Food & drink','medium',true,true,'Food & drink-8','gelato','language','Food & drink',false,0.06),
('Food & drink-9','Food & drink','easy',true,true,'Food & drink-9','potato','other','Food & drink',false,0.06),
('Food & drink-10','Food & drink','medium',true,true,'Food & drink-10','japan','food','Food & drink',false,0.06),
('Food & drink-11','Food & drink','hard',true,true,'Food & drink-11','ghee','other','Food & drink',false,0.06),
('Food & drink-12','Food & drink','easy',true,true,'Food & drink-12','grape','plants','Food & drink',false,0.06),
('Food & drink-13','Food & drink','easy',true,true,'Food & drink-13','almond','food','Food & drink',false,0.06),
('Food & drink-14','Food & drink','medium',true,true,'Food & drink-14','greece','food','Food & drink',false,0.06),
('Food & drink-15','Food & drink','medium',true,true,'Food & drink-15','citrus fruit','plants','Food & drink',false,0.06),
('Food & drink-16','Food & drink','medium',true,true,'Food & drink-16','chickpeas or broad beans','food','Food & drink',false,0.06),
('Food & drink-17','Food & drink','medium',true,true,'Food & drink-17','french onion soup','food','Food & drink',false,0.06),
('Food & drink-18','Food & drink','hard',true,true,'Food & drink-18','saffron','plants','Food & drink',false,0.06),
('Food & drink-19','Food & drink','hard',true,true,'Food & drink-19','sauerkraut','food','Food & drink',false,0.06),
('Food & drink-20','Food & drink','hard',true,true,'Food & drink-20','tiramisu','other','Food & drink',false,0.06),
('Food & drink-21','Food & drink','hard',true,true,'Food & drink-21','gruyre','food','Food & drink',false,0.06),
('History-0','History','easy',true,true,'History-0','moon','people','History',false,0.06),
('History-1','History','easy',true,true,'History-1','titanic','other','History',false,0.06),
('History-2','History','medium',true,true,'History-2','george vi','people','History',false,0.06),
('History-3','History','medium',true,true,'History-3','dates-11th','dates','History',false,0.06),
('History-4','History','medium',true,true,'History-4','tim bernerslee','people','History',false,0.06),
('History-5','History','hard',true,true,'History-5','dates-1989','dates','History',false,0.06),
('History-6','History','hard',true,true,'History-6','inca','other','History',false,0.06),
('History-7','History','medium',true,true,'History-7','olympic','cities','History',false,0.06),
('History-8','History','easy',true,true,'History-8','queen','people','History',false,0.06),
('History-9','History','medium',true,true,'History-9','amelia earhart','water','History',false,0.06),
('History-10','History','hard',true,true,'History-10','magna carta','other','History',false,0.06),
('History-11','History','medium',true,true,'History-11','romans','other','History',false,0.06),
('History-12','History','easy',true,true,'History-12','egyptians','other','History',false,0.06),
('History-13','History','medium',true,true,'History-13','sputnik 1','other','History',false,0.06),
('History-14','History','medium',true,true,'History-14','henry viii','other','History',false,0.06),
('History-15','History','medium',true,true,'History-15','margaret thatcher','people','History',false,0.06),
('History-16','History','medium',true,true,'History-16','florence nightingale','other','History',false,0.06),
('History-17','History','hard',true,true,'History-17','pompeii','cities','History',false,0.06),
('History-18','History','hard',true,true,'History-18','william the conqueror','people','History',false,0.06),
('History-19','History','hard',true,true,'History-19','edward jenner','other','History',false,0.06),
('History-20','History','hard',true,true,'History-20','domesday book','other','History',false,0.06),
('History-21','History','hard',true,true,'History-21','rome','other','History',false,0.06) on conflict(id) do update set category=excluded.category,level=excluded.level,choice=excluded.choice,active=excluded.active,fact_key=excluded.fact_key,subject=excluded.subject,subtopic=excluded.subtopic,bucket=excluded.bucket,maths=excluded.maths,weight=excluded.weight;
insert into public.family_speed_questions(id,category,level,prompt,options,answer) values
('p6','Riddles & puzzles','easy','Which number comes next: 2, 4, 8, 16, ?','["32","35","38","29"]'::jsonb,'32'),
('p13','Riddles & puzzles','medium','Find the hidden number: 4, 9, 16, 25, 36, ?','["49","54","59","44"]'::jsonb,'49'),
('p17','Riddles & puzzles','medium','I am a three-digit number. My tens digit is five. My hundreds digit is twice my units digit. My digits add to eleven. What number am I?','["452","497","542","407"]'::jsonb,'452'),
('p20','Riddles & puzzles','hard','A gift costs £110 including a decoration. The gift costs £100 more than the decoration. How much does the decoration cost in pounds?','["5","6","7","4"]'::jsonb,'5'),
('p25','Riddles & puzzles','hard','How many times does the digit 9 appear in the whole numbers 1 through 100?','["20","22","24","18"]'::jsonb,'20'),
('p28','Riddles & puzzles','hard','A number multiplied by itself is 81. What is the positive number?','["9","10","11","8"]'::jsonb,'9'),
('p33','Riddles & puzzles','medium','What number is half of a quarter of 80?','["10","11","12","9"]'::jsonb,'10'),
('p36','Riddles & puzzles','medium','What is the Roman numeral XL in ordinary numbers?','["40","44","48","36"]'::jsonb,'40'),
('p37','Riddles & puzzles','hard','If five machines make five items in five minutes, how many minutes do 100 machines take to make 100 items?','["5","6","7","4"]'::jsonb,'5'),
('p41','Christmas','easy','What is the name of the reindeer with the shiny red nose?','["rudolph","Dasher","Comet","Blitzen"]'::jsonb,'rudolph'),
('p42','Christmas','easy','Which plant do people traditionally kiss underneath at Christmas?','["mistletoe","Holly","Ivy","Fir"]'::jsonb,'mistletoe'),
('p44','Christmas','easy','What day comes immediately after Christmas Day in Britain?','["boxing day","Christmas Eve","New Year’s Day","Twelfth Night"]'::jsonb,'boxing day'),
('p48','Christmas','easy','What bird is traditionally served as the main course at many British Christmas dinners?','["turkey","Duck","Goose","Chicken"]'::jsonb,'turkey'),
('p54','Christmas','easy','What is the snowman called in the animated Disney film Frozen?','["olaf","Sven","Kristoff","Hans"]'::jsonb,'olaf'),
('p55','Christmas','medium','What is the first name of Scrooge in A Christmas Carol?','["ebenezer","Jacob","Oliver","Arthur"]'::jsonb,'ebenezer'),
('p56','Christmas','medium','Which author wrote A Christmas Carol?','["charles dickens","Jane Austen","Thomas Hardy","Robert Louis Stevenson"]'::jsonb,'charles dickens'),
('p59','Christmas','medium','What is the name of the boy accidentally left behind in Home Alone?','["kevin","Harry","Buzz","Peter"]'::jsonb,'kevin'),
('p60','Christmas','medium','Which composer wrote the music for The Nutcracker ballet?','["tchaikovsky","Mozart","Bach","Beethoven"]'::jsonb,'tchaikovsky'),
('p63','Christmas','medium','Which country is credited with the modern Christmas tree tradition?','["germany","France","Italy","Norway"]'::jsonb,'germany'),
('p71','Christmas','hard','If you open one calendar door daily from 1 December to 24 December, how many doors have you opened by the end of 18 December?','["18","20","22","16"]'::jsonb,'18'),
('p75','Christmas','hard','Which language gives us the festive greeting Feliz Navidad?','["spanish","Italian","Portuguese","French"]'::jsonb,'spanish'),
('p77','Christmas','hard','Which evergreen tree gives its name to a Christmas carol whose German title is O Tannenbaum?','["fir","Oak","Birch","Beech"]'::jsonb,'fir'),
('p87','Christmas','easy','What animal pulls Santa’s sleigh in the usual Christmas story?','["reindeer","Horses","Elk","Donkeys"]'::jsonb,'reindeer'),
('p89','Christmas','medium','How many days elapse from 25 December to 1 January?','["7","8","9","6"]'::jsonb,'7'),
('p91','General knowledge','easy','What is the capital of France?','["paris","Madrid","Rome","Berlin"]'::jsonb,'paris'),
('p93','General knowledge','easy','What planet is known as the Red Planet?','["mars","Venus","Jupiter","Mercury"]'::jsonb,'mars'),
('p94','General knowledge','easy','What is the largest ocean on Earth?','["pacific","Atlantic","Indian","Arctic"]'::jsonb,'pacific'),
('p101','General knowledge','medium','Which planet is the largest in our solar system?','["jupiter","Saturn","Neptune","Earth"]'::jsonb,'jupiter'),
('p104','General knowledge','medium','What is the capital of Canada?','["ottawa","Toronto","Vancouver","Montreal"]'::jsonb,'ottawa'),
('p106','General knowledge','medium','What is the name of the longest river entirely in the UK?','["severn","Thames","Trent","Clyde"]'::jsonb,'severn'),
('p112','General knowledge','hard','Which chemical element has the symbol Fe?','["iron","Lead","Tin","Copper"]'::jsonb,'iron'),
('p113','General knowledge','hard','What is the name of the process by which plants use light to produce sugars?','["photosynthesis","Respiration","Fermentation","Germination"]'::jsonb,'photosynthesis'),
('p115','General knowledge','hard','What is the capital of Iceland?','["reykjavik","Oslo","Helsinki","Stockholm"]'::jsonb,'reykjavik'),
('p116','General knowledge','hard','Which number is the only even prime number?','["2","3","4","1"]'::jsonb,'2'),
('p120','General knowledge','hard','Which of the Earth’s layers sits directly beneath its crust?','["mantle","Inner core","Outer core","Atmosphere"]'::jsonb,'mantle'),
('p223','Number puzzles','hard','A £60 item is discounted by 10%. What is the sale price in pounds?','["54","59","64","49"]'::jsonb,'54'),
('p226','Logic','hard','Three consecutive whole numbers add up to 24. What is the largest?','["9","10","11","8"]'::jsonb,'9'),
('p227','Number puzzles','easy','You have 12 sweets. You give 3 away. How many remain?','["9","10","11","8"]'::jsonb,'9'),
('p230','Number puzzles','hard','What is 9 squared minus 8 squared?','["17","19","21","15"]'::jsonb,'17'),
('p231','Number puzzles','easy','A family has 4 gifts and buys 4 more. How many gifts do they now have?','["8","9","10","7"]'::jsonb,'8'),
('p234','Logic','medium','Complete the sequence: 4, 8, 12, 16, ?','["20","22","24","18"]'::jsonb,'20'),
('p235','Number puzzles','medium','A journey begins at 09:07 and ends at 09:35. How many minutes does it take?','["28","31","34","25"]'::jsonb,'28'),
('p238','Logic','hard','Find the next number: 4, 7, 12, 19, ?','["28","31","34","25"]'::jsonb,'28'),
('p239','Number puzzles','medium','You need 4 identical items at £6 each. You pay with £35. How much change do you receive? Enter pounds.','["11","12","13","10"]'::jsonb,'11'),
('p242','Number puzzles','medium','A box contains 5 packets with 5 chocolates each. How many chocolates are in the box?','["25","28","31","22"]'::jsonb,'25'),
('p245','Number puzzles','medium','A journey begins at 09:14 and ends at 09:45. How many minutes does it take?','["31","34","37","28"]'::jsonb,'31'),
('p246','Logic','hard','Three consecutive whole numbers add up to 30. What is the largest?','["11","12","13","10"]'::jsonb,'11'),
('p249','Number puzzles','medium','You need 5 identical items at £7 each. You pay with £47. How much change do you receive? Enter pounds.','["12","13","14","11"]'::jsonb,'12'),
('p250','Number puzzles','hard','What is 11 squared minus 10 squared?','["21","23","25","19"]'::jsonb,'21'),
('p253','Number puzzles','hard','A £120 item is discounted by 25%. What is the sale price in pounds?','["90","99","108","81"]'::jsonb,'90'),
('p254','Logic','medium','Complete the sequence: 6, 12, 18, 24, ?','["30","33","36","27"]'::jsonb,'30'),
('p257','Number puzzles','easy','You have 24 sweets. You give 6 away. How many remain?','["18","20","22","16"]'::jsonb,'18'),
('p258','Logic','hard','Find the next number: 6, 11, 18, 27, ?','["38","42","46","34"]'::jsonb,'38'),
('p261','Number puzzles','easy','A family has 7 gifts and buys 7 more. How many gifts do they now have?','["14","15","16","13"]'::jsonb,'14'),
('p262','Number puzzles','medium','A box contains 7 packets with 7 chocolates each. How many chocolates are in the box?','["49","54","59","44"]'::jsonb,'49'),
('p264','Logic','medium','Complete the sequence: 7, 14, 21, 28, ?','["35","39","43","31"]'::jsonb,'35'),
('p265','Number puzzles','medium','A journey begins at 09:28 and ends at 10:05. How many minutes does it take?','["37","41","45","33"]'::jsonb,'37'),
('p268','Logic','hard','Find the next number: 7, 13, 21, 31, ?','["43","47","51","39"]'::jsonb,'43'),
('p269','Number puzzles','medium','You need 7 identical items at £9 each. You pay with £77. How much change do you receive? Enter pounds.','["14","15","16","13"]'::jsonb,'14'),
('p272','Number puzzles','medium','A box contains 8 packets with 8 chocolates each. How many chocolates are in the box?','["64","70","76","58"]'::jsonb,'64'),
('p273','Number puzzles','hard','A £160 item is discounted by 35%. What is the sale price in pounds?','["104","114","124","94"]'::jsonb,'104'),
('p276','Logic','hard','Three consecutive whole numbers add up to 39. What is the largest?','["14","15","16","13"]'::jsonb,'14'),
('p277','Number puzzles','easy','You have 32 sweets. You give 8 away. How many remain?','["24","26","28","22"]'::jsonb,'24'),
('p280','Number puzzles','hard','What is 14 squared minus 13 squared?','["27","30","33","24"]'::jsonb,'27'),
('p281','Number puzzles','easy','A family has 9 gifts and buys 9 more. How many gifts do they now have?','["18","20","22","16"]'::jsonb,'18'),
('p284','Logic','medium','Complete the sequence: 9, 18, 27, 36, ?','["45","50","55","40"]'::jsonb,'45'),
('p287','Number puzzles','easy','You have 36 sweets. You give 9 away. How many remain?','["27","30","33","24"]'::jsonb,'27'),
('p288','Logic','hard','Find the next number: 9, 17, 27, 39, ?','["53","58","63","48"]'::jsonb,'53'),
('p291','Number puzzles','easy','A family has 10 gifts and buys 10 more. How many gifts do they now have?','["20","22","24","18"]'::jsonb,'20'),
('p292','Number puzzles','medium','A box contains 10 packets with 10 chocolates each. How many chocolates are in the box?','["100","110","120","90"]'::jsonb,'100'),
('p295','Number puzzles','medium','A journey begins at 09:49 and ends at 10:35. How many minutes does it take?','["46","51","56","41"]'::jsonb,'46'),
('p296','Logic','hard','Three consecutive whole numbers add up to 45. What is the largest?','["16","18","20","14"]'::jsonb,'16'),
('p299','Number puzzles','medium','You need 5 identical items at £5 each. You pay with £42. How much change do you receive? Enter pounds.','["17","19","21","15"]'::jsonb,'17'),
('p300','Number puzzles','hard','What is 16 squared minus 15 squared?','["31","34","37","28"]'::jsonb,'31'),
('p303','Number puzzles','hard','A £220 item is discounted by 50%. What is the sale price in pounds?','["110","121","132","99"]'::jsonb,'110'),
('p306','Logic','hard','Three consecutive whole numbers add up to 48. What is the largest?','["17","19","21","15"]'::jsonb,'17'),
('p307','Number puzzles','easy','You have 36 sweets. You give 3 away. How many remain?','["33","36","39","30"]'::jsonb,'33'),
('p310','Number puzzles','hard','What is 17 squared minus 16 squared?','["33","36","39","30"]'::jsonb,'33'),
('p311','Number puzzles','easy','A family has 12 gifts and buys 4 more. How many gifts do they now have?','["16","18","20","14"]'::jsonb,'16'),
('p314','Logic','medium','Complete the sequence: 12, 16, 20, 24, ?','["28","31","34","25"]'::jsonb,'28'),
('p315','Number puzzles','medium','A journey begins at 10:03 and ends at 10:55. How many minutes does it take?','["52","57","62","47"]'::jsonb,'52'),
('p318','Logic','hard','Find the next number: 12, 14, 18, 24, ?','["32","35","38","29"]'::jsonb,'32'),
('p319','Number puzzles','medium','You need 7 identical items at £7 each. You pay with £68. How much change do you receive? Enter pounds.','["19","21","23","17"]'::jsonb,'19'),
('p322','Number puzzles','medium','A box contains 13 packets with 5 chocolates each. How many chocolates are in the box?','["65","72","79","58"]'::jsonb,'65'),
('p323','Number puzzles','hard','A £260 item is discounted by 15%. What is the sale price in pounds?','["221","243","265","199"]'::jsonb,'221'),
('p325','Number puzzles','medium','A journey begins at 10:10 and ends at 11:05. How many minutes does it take?','["55","61","67","49"]'::jsonb,'55'),
('p326','Logic','hard','Three consecutive whole numbers add up to 54. What is the largest?','["19","21","23","17"]'::jsonb,'19'),
('p329','Number puzzles','medium','You need 3 identical items at £8 each. You pay with £44. How much change do you receive? Enter pounds.','["20","22","24","18"]'::jsonb,'20'),
('p330','Number puzzles','hard','What is 19 squared minus 18 squared?','["37","41","45","33"]'::jsonb,'37'),
('p333','Number puzzles','hard','A £280 item is discounted by 20%. What is the sale price in pounds?','["224","246","268","202"]'::jsonb,'224'),
('p334','Logic','medium','Complete the sequence: 14, 20, 26, 32, ?','["38","42","46","34"]'::jsonb,'38'),
('p337','Number puzzles','easy','You have 48 sweets. You give 6 away. How many remain?','["42","46","50","38"]'::jsonb,'42'),
('p338','Logic','hard','Find the next number: 14, 18, 24, 32, ?','["42","46","50","38"]'::jsonb,'42'),
('p341','Number puzzles','easy','A family has 15 gifts and buys 7 more. How many gifts do they now have?','["22","24","26","20"]'::jsonb,'22'),
('p342','Number puzzles','medium','A box contains 15 packets with 7 chocolates each. How many chocolates are in the box?','["105","116","127","94"]'::jsonb,'105'),
('p344','Logic','medium','Complete the sequence: 15, 22, 29, 36, ?','["43","47","51","39"]'::jsonb,'43'),
('p345','Number puzzles','medium','A journey begins at 10:24 and ends at 11:25. How many minutes does it take?','["61","67","73","55"]'::jsonb,'61'),
('p348','Logic','hard','Find the next number: 15, 20, 27, 36, ?','["47","52","57","42"]'::jsonb,'47'),
('p349','Number puzzles','medium','You need 5 identical items at £10 each. You pay with £72. How much change do you receive? Enter pounds.','["22","24","26","20"]'::jsonb,'22'),
('p352','Number puzzles','medium','A box contains 16 packets with 8 chocolates each. How many chocolates are in the box?','["128","141","154","115"]'::jsonb,'128'),
('p353','Number puzzles','hard','A £320 item is discounted by 30%. What is the sale price in pounds?','["224","246","268","202"]'::jsonb,'224'),
('p356','Logic','hard','Three consecutive whole numbers add up to 63. What is the largest?','["22","24","26","20"]'::jsonb,'22'),
('p357','Number puzzles','easy','You have 56 sweets. You give 8 away. How many remain?','["48","53","58","43"]'::jsonb,'48'),
('p360','Number puzzles','hard','What is 22 squared minus 21 squared?','["43","47","51","39"]'::jsonb,'43'),
('p361','Number puzzles','easy','A family has 17 gifts and buys 9 more. How many gifts do they now have?','["26","29","32","23"]'::jsonb,'26'),
('p364','Logic','medium','Complete the sequence: 17, 26, 35, 44, ?','["53","58","63","48"]'::jsonb,'53'),
('p367','Number puzzles','easy','You have 60 sweets. You give 9 away. How many remain?','["51","56","61","46"]'::jsonb,'51'),
('p368','Logic','hard','Find the next number: 17, 24, 33, 44, ?','["57","63","69","51"]'::jsonb,'57'),
('p371','Number puzzles','easy','A family has 18 gifts and buys 10 more. How many gifts do they now have?','["28","31","34","25"]'::jsonb,'28'),
('p372','Number puzzles','medium','A box contains 18 packets with 10 chocolates each. How many chocolates are in the box?','["180","198","216","162"]'::jsonb,'180'),
('p375','Number puzzles','medium','A journey begins at 10:45 and ends at 11:55. How many minutes does it take?','["70","77","84","63"]'::jsonb,'70'),
('p376','Logic','hard','Three consecutive whole numbers add up to 69. What is the largest?','["24","26","28","22"]'::jsonb,'24'),
('p379','Number puzzles','medium','You need 3 identical items at £6 each. You pay with £43. How much change do you receive? Enter pounds.','["25","28","31","22"]'::jsonb,'25'),
('p380','Number puzzles','hard','What is 24 squared minus 23 squared?','["47","52","57","42"]'::jsonb,'47'),
('p383','Number puzzles','hard','A £380 item is discounted by 45%. What is the sale price in pounds?','["209","230","251","188"]'::jsonb,'209'),
('p384','Logic','medium','Complete the sequence: 19, 22, 25, 28, ?','["31","34","37","28"]'::jsonb,'31'),
('p386','Logic','hard','Three consecutive whole numbers add up to 72. What is the largest?','["25","28","31","22"]'::jsonb,'25'),
('p387','Number puzzles','easy','You have 60 sweets. You give 3 away. How many remain?','["57","63","69","51"]'::jsonb,'57'),
('p390','Number puzzles','hard','What is 25 squared minus 24 squared?','["49","54","59","44"]'::jsonb,'49'),
('p391','Number puzzles','easy','A family has 20 gifts and buys 4 more. How many gifts do they now have?','["24","26","28","22"]'::jsonb,'24'),
('p394','Logic','medium','Complete the sequence: 20, 24, 28, 32, ?','["36","40","44","32"]'::jsonb,'36'),
('p395','Number puzzles','medium','A journey begins at 10:59 and ends at 12:15. How many minutes does it take?','["76","84","92","68"]'::jsonb,'76'),
('p398','Logic','hard','Find the next number: 20, 30, 42, 56, ?','["72","79","86","65"]'::jsonb,'72'),
('p399','Number puzzles','medium','You need 5 identical items at £8 each. You pay with £67. How much change do you receive? Enter pounds.','["27","30","33","24"]'::jsonb,'27'),
('p402','Number puzzles','medium','A box contains 21 packets with 5 chocolates each. How many chocolates are in the box?','["105","116","127","94"]'::jsonb,'105'),
('p403','Number puzzles','hard','A £420 item is discounted by 10%. What is the sale price in pounds?','["378","416","454","340"]'::jsonb,'378'),
('p405','Number puzzles','medium','A journey begins at 11:06 and ends at 12:25. How many minutes does it take?','["79","87","95","71"]'::jsonb,'79'),
('p406','Logic','hard','Three consecutive whole numbers add up to 78. What is the largest?','["27","30","33","24"]'::jsonb,'27'),
('p409','Number puzzles','medium','You need 6 identical items at £9 each. You pay with £82. How much change do you receive? Enter pounds.','["28","31","34","25"]'::jsonb,'28'),
('p410','Number puzzles','hard','What is 27 squared minus 26 squared?','["53","58","63","48"]'::jsonb,'53'),
('p413','Number puzzles','hard','A £440 item is discounted by 15%. What is the sale price in pounds?','["374","411","448","337"]'::jsonb,'374'),
('p414','Logic','medium','Complete the sequence: 22, 28, 34, 40, ?','["46","51","56","41"]'::jsonb,'46'),
('p417','Number puzzles','easy','You have 72 sweets. You give 6 away. How many remain?','["66","73","80","59"]'::jsonb,'66'),
('p418','Logic','hard','Find the next number: 22, 25, 30, 37, ?','["46","51","56","41"]'::jsonb,'46'),
('p421','Number puzzles','easy','A family has 23 gifts and buys 7 more. How many gifts do they now have?','["30","33","36","27"]'::jsonb,'30'),
('p422','Number puzzles','medium','A box contains 23 packets with 7 chocolates each. How many chocolates are in the box?','["161","177","193","145"]'::jsonb,'161'),
('p425','Number puzzles','medium','A journey begins at 11:20 and ends at 12:45. How many minutes does it take?','["85","94","103","76"]'::jsonb,'85'),
('p428','Logic','hard','Find the next number: 23, 27, 33, 41, ?','["51","56","61","46"]'::jsonb,'51'),
('p429','Number puzzles','medium','You need 3 identical items at £11 each. You pay with £63. How much change do you receive? Enter pounds.','["30","33","36","27"]'::jsonb,'30'),
('p432','Number puzzles','medium','A box contains 24 packets with 8 chocolates each. How many chocolates are in the box?','["192","211","230","173"]'::jsonb,'192'),
('p433','Number puzzles','hard','A £480 item is discounted by 25%. What is the sale price in pounds?','["360","396","432","324"]'::jsonb,'360'),
('p436','Logic','hard','Three consecutive whole numbers add up to 87. What is the largest?','["30","33","36","27"]'::jsonb,'30'),
('p437','Number puzzles','easy','You have 80 sweets. You give 8 away. How many remain?','["72","79","86","65"]'::jsonb,'72'),
('p440','Number puzzles','hard','What is 30 squared minus 29 squared?','["59","65","71","53"]'::jsonb,'59'),
('p441','Number puzzles','easy','A family has 25 gifts and buys 9 more. How many gifts do they now have?','["34","37","40","31"]'::jsonb,'34'),
('p444','Logic','medium','Complete the sequence: 25, 34, 43, 52, ?','["61","67","73","55"]'::jsonb,'61'),
('p445','Number puzzles','medium','A journey begins at 11:34 and ends at 13:05. How many minutes does it take?','["91","100","109","82"]'::jsonb,'91'),
('p447','Number puzzles','easy','You have 84 sweets. You give 9 away. How many remain?','["75","83","91","67"]'::jsonb,'75'),
('p448','Logic','hard','Find the next number: 25, 31, 39, 49, ?','["61","67","73","55"]'::jsonb,'61'),
('p451','Number puzzles','easy','A family has 26 gifts and buys 10 more. How many gifts do they now have?','["36","40","44","32"]'::jsonb,'36'),
('p452','Number puzzles','medium','A box contains 26 packets with 10 chocolates each. How many chocolates are in the box?','["260","286","312","234"]'::jsonb,'260'),
('p455','Number puzzles','medium','A journey begins at 11:41 and ends at 13:15. How many minutes does it take?','["94","103","112","85"]'::jsonb,'94'),
('p456','Logic','hard','Three consecutive whole numbers add up to 93. What is the largest?','["32","35","38","29"]'::jsonb,'32'),
('p459','Number puzzles','medium','You need 6 identical items at £7 each. You pay with £75. How much change do you receive? Enter pounds.','["33","36","39","30"]'::jsonb,'33'),
('p460','Number puzzles','hard','What is 32 squared minus 31 squared?','["63","69","75","57"]'::jsonb,'63'),
('p463','Number puzzles','hard','A £540 item is discounted by 40%. What is the sale price in pounds?','["324","356","388","292"]'::jsonb,'324'),
('p464','Logic','medium','Complete the sequence: 27, 30, 33, 36, ?','["39","43","47","35"]'::jsonb,'39'),
('p466','Logic','hard','Three consecutive whole numbers add up to 96. What is the largest?','["33","36","39","30"]'::jsonb,'33'),
('p467','Number puzzles','easy','You have 84 sweets. You give 3 away. How many remain?','["81","89","97","73"]'::jsonb,'81'),
('p470','Number puzzles','hard','What is 33 squared minus 32 squared?','["65","72","79","58"]'::jsonb,'65'),
('p471','Number puzzles','easy','A family has 28 gifts and buys 4 more. How many gifts do they now have?','["32","35","38","29"]'::jsonb,'32'),
('p474','Logic','medium','Complete the sequence: 28, 32, 36, 40, ?','["44","48","52","40"]'::jsonb,'44'),
('p475','Number puzzles','medium','A journey begins at 11:55 and ends at 13:35. How many minutes does it take?','["100","110","120","90"]'::jsonb,'100'),
('p478','Logic','hard','Find the next number: 28, 37, 48, 61, ?','["76","84","92","68"]'::jsonb,'76'),
('p479','Number puzzles','medium','You need 3 identical items at £9 each. You pay with £62. How much change do you receive? Enter pounds.','["35","39","43","31"]'::jsonb,'35'),
('p482','Number puzzles','medium','A box contains 29 packets with 5 chocolates each. How many chocolates are in the box?','["145","160","175","130"]'::jsonb,'145'),
('p483','Number puzzles','hard','A £580 item is discounted by 50%. What is the sale price in pounds?','["290","319","348","261"]'::jsonb,'290'),
('p486','Logic','hard','Three consecutive whole numbers add up to 102. What is the largest?','["35","39","43","31"]'::jsonb,'35'),
('p489','Number puzzles','medium','You need 4 identical items at £10 each. You pay with £76. How much change do you receive? Enter pounds.','["36","40","44","32"]'::jsonb,'36'),
('p490','Number puzzles','hard','What is 35 squared minus 34 squared?','["69","76","83","62"]'::jsonb,'69'),
('p493','Number puzzles','hard','A £600 item is discounted by 10%. What is the sale price in pounds?','["540","594","648","486"]'::jsonb,'540'),
('p494','Logic','medium','Complete the sequence: 30, 36, 42, 48, ?','["54","59","64","49"]'::jsonb,'54'),
('p497','Number puzzles','easy','You have 96 sweets. You give 6 away. How many remain?','["90","99","108","81"]'::jsonb,'90'),
('p498','Logic','hard','Find the next number: 30, 32, 36, 42, ?','["50","55","60","45"]'::jsonb,'50'),
('p501','Number puzzles','easy','A family has 31 gifts and buys 7 more. How many gifts do they now have?','["38","42","46","34"]'::jsonb,'38'),
('p502','Number puzzles','medium','A box contains 31 packets with 7 chocolates each. How many chocolates are in the box?','["217","239","261","195"]'::jsonb,'217'),
('p505','Number puzzles','medium','A journey begins at 12:16 and ends at 14:05. How many minutes does it take?','["109","120","131","98"]'::jsonb,'109'),
('p506','Logic','hard','Three consecutive whole numbers add up to 108. What is the largest?','["37","41","45","33"]'::jsonb,'37'),
('p508','Logic','hard','Find the next number: 31, 34, 39, 46, ?','["55","61","67","49"]'::jsonb,'55'),
('p509','Number puzzles','medium','You need 6 identical items at £5 each. You pay with £68. How much change do you receive? Enter pounds.','["38","42","46","34"]'::jsonb,'38'),
('p512','Number puzzles','medium','A box contains 32 packets with 8 chocolates each. How many chocolates are in the box?','["256","282","308","230"]'::jsonb,'256'),
('p513','Number puzzles','hard','A £640 item is discounted by 20%. What is the sale price in pounds?','["512","563","614","461"]'::jsonb,'512'),
('p516','Logic','hard','Three consecutive whole numbers add up to 111. What is the largest?','["38","42","46","34"]'::jsonb,'38'),
('p517','Number puzzles','easy','You have 104 sweets. You give 8 away. How many remain?','["96","106","116","86"]'::jsonb,'96'),
('p520','Number puzzles','hard','What is 38 squared minus 37 squared?','["75","83","91","67"]'::jsonb,'75'),
('p521','Number puzzles','easy','A family has 33 gifts and buys 9 more. How many gifts do they now have?','["42","46","50","38"]'::jsonb,'42'),
('p524','Logic','medium','Complete the sequence: 33, 42, 51, 60, ?','["69","76","83","62"]'::jsonb,'69'),
('p525','Number puzzles','medium','A journey begins at 12:30 and ends at 14:25. How many minutes does it take?','["115","127","139","103"]'::jsonb,'115'),
('p527','Number puzzles','easy','You have 108 sweets. You give 9 away. How many remain?','["99","109","119","89"]'::jsonb,'99'),
('p528','Logic','hard','Find the next number: 33, 38, 45, 54, ?','["65","72","79","58"]'::jsonb,'65'),
('p531','Number puzzles','easy','A family has 34 gifts and buys 10 more. How many gifts do they now have?','["44","48","52","40"]'::jsonb,'44'),
('p532','Number puzzles','medium','A box contains 34 packets with 10 chocolates each. How many chocolates are in the box?','["340","374","408","306"]'::jsonb,'340'),
('p535','Number puzzles','medium','A journey begins at 12:37 and ends at 14:35. How many minutes does it take?','["118","130","142","106"]'::jsonb,'118'),
('p536','Logic','hard','Three consecutive whole numbers add up to 117. What is the largest?','["40","44","48","36"]'::jsonb,'40'),
('p539','Number puzzles','medium','You need 4 identical items at £8 each. You pay with £73. How much change do you receive? Enter pounds.','["41","45","49","37"]'::jsonb,'41'),
('p540','Number puzzles','hard','What is 40 squared minus 39 squared?','["79","87","95","71"]'::jsonb,'79'),
('p543','Number puzzles','hard','A £700 item is discounted by 35%. What is the sale price in pounds?','["455","501","547","409"]'::jsonb,'455'),
('p544','Logic','medium','Complete the sequence: 35, 38, 41, 44, ?','["47","52","57","42"]'::jsonb,'47'),
('p547','Number puzzles','easy','You have 108 sweets. You give 3 away. How many remain?','["105","116","127","94"]'::jsonb,'105'),
('p550','Number puzzles','hard','What is 41 squared minus 40 squared?','["81","89","97","73"]'::jsonb,'81'),
('p551','Number puzzles','easy','A family has 36 gifts and buys 4 more. How many gifts do they now have?','["40","44","48","36"]'::jsonb,'40'),
('p554','Logic','medium','Complete the sequence: 36, 40, 44, 48, ?','["52","57","62","47"]'::jsonb,'52'),
('p555','Number puzzles','medium','A journey begins at 12:51 and ends at 14:55. How many minutes does it take?','["124","136","148","112"]'::jsonb,'124'),
('p558','Logic','hard','Find the next number: 36, 44, 54, 66, ?','["80","88","96","72"]'::jsonb,'80'),
('p559','Number puzzles','medium','You need 6 identical items at £10 each. You pay with £103. How much change do you receive? Enter pounds.','["43","47","51","39"]'::jsonb,'43'),
('p562','Number puzzles','medium','A box contains 37 packets with 5 chocolates each. How many chocolates are in the box?','["185","204","223","166"]'::jsonb,'185'),
('p563','Number puzzles','hard','A £740 item is discounted by 45%. What is the sale price in pounds?','["407","448","489","366"]'::jsonb,'407'),
('p566','Logic','hard','Three consecutive whole numbers add up to 126. What is the largest?','["43","47","51","39"]'::jsonb,'43'),
('p567','Number puzzles','easy','You have 116 sweets. You give 5 away. How many remain?','["111","122","133","100"]'::jsonb,'111'),
('p569','Number puzzles','medium','You need 7 identical items at £11 each. You pay with £121. How much change do you receive? Enter pounds.','["44","48","52","40"]'::jsonb,'44'),
('p570','Number puzzles','hard','What is 43 squared minus 42 squared?','["85","94","103","76"]'::jsonb,'85'),
('p573','Number puzzles','hard','A £760 item is discounted by 50%. What is the sale price in pounds?','["380","418","456","342"]'::jsonb,'380'),
('p574','Logic','medium','Complete the sequence: 38, 44, 50, 56, ?','["62","68","74","56"]'::jsonb,'62'),
('p577','Number puzzles','easy','You have 120 sweets. You give 6 away. How many remain?','["114","125","136","103"]'::jsonb,'114'),
('p578','Logic','hard','Find the next number: 38, 48, 60, 74, ?','["90","99","108","81"]'::jsonb,'90'),
('p581','Number puzzles','easy','A family has 39 gifts and buys 7 more. How many gifts do they now have?','["46","51","56","41"]'::jsonb,'46'),
('p582','Number puzzles','medium','A box contains 39 packets with 7 chocolates each. How many chocolates are in the box?','["273","300","327","246"]'::jsonb,'273'),
('p585','Number puzzles','medium','A journey begins at 13:12 and ends at 15:25. How many minutes does it take?','["133","146","159","120"]'::jsonb,'133'),
('p586','Logic','hard','Three consecutive whole numbers add up to 132. What is the largest?','["45","50","55","40"]'::jsonb,'45'),
('p588','Logic','hard','Find the next number: 39, 41, 45, 51, ?','["59","65","71","53"]'::jsonb,'59'),
('p589','Number puzzles','medium','You need 4 identical items at £6 each. You pay with £70. How much change do you receive? Enter pounds.','["46","51","56","41"]'::jsonb,'46'),
('p592','Number puzzles','medium','A box contains 40 packets with 8 chocolates each. How many chocolates are in the box?','["320","352","384","288"]'::jsonb,'320'),
('p593','Number puzzles','hard','A £800 item is discounted by 15%. What is the sale price in pounds?','["680","748","816","612"]'::jsonb,'680'),
('p596','Logic','hard','Three consecutive whole numbers add up to 135. What is the largest?','["46","51","56","41"]'::jsonb,'46'),
('p597','Number puzzles','easy','You have 128 sweets. You give 8 away. How many remain?','["120","132","144","108"]'::jsonb,'120'),
('p600','Number puzzles','hard','What is 46 squared minus 45 squared?','["91","100","109","82"]'::jsonb,'91'),
('p601','Number puzzles','easy','A family has 41 gifts and buys 9 more. How many gifts do they now have?','["50","55","60","45"]'::jsonb,'50'),
('p604','Logic','medium','Complete the sequence: 41, 50, 59, 68, ?','["77","85","93","69"]'::jsonb,'77'),
('p605','Number puzzles','medium','A journey begins at 13:26 and ends at 15:45. How many minutes does it take?','["139","153","167","125"]'::jsonb,'139'),
('p608','Logic','hard','Find the next number: 41, 45, 51, 59, ?','["69","76","83","62"]'::jsonb,'69'),
('p611','Number puzzles','easy','A family has 42 gifts and buys 10 more. How many gifts do they now have?','["52","57","62","47"]'::jsonb,'52'),
('p612','Number puzzles','medium','A box contains 42 packets with 10 chocolates each. How many chocolates are in the box?','["420","462","504","378"]'::jsonb,'420'),
('p615','Number puzzles','medium','A journey begins at 13:33 and ends at 15:55. How many minutes does it take?','["142","156","170","128"]'::jsonb,'142'),
('p616','Logic','hard','Three consecutive whole numbers add up to 141. What is the largest?','["48","53","58","43"]'::jsonb,'48'),
('p619','Number puzzles','medium','You need 7 identical items at £9 each. You pay with £112. How much change do you receive? Enter pounds.','["49","54","59","44"]'::jsonb,'49'),
('p620','Number puzzles','hard','What is 48 squared minus 47 squared?','["95","105","115","85"]'::jsonb,'95'),
('p623','Christmas','hard','A shop sells 4 boxes of ornaments at £8 per box. Everything is reduced by 25%. What is the total price in pounds?','["24","26","28","22"]'::jsonb,'24'),
('p624','Christmas','easy','There are 5 stockings with 3 treats in each. How many treats are there?','["15","17","19","13"]'::jsonb,'15'),
('p627','Christmas','easy','There are 6 stockings with 4 treats in each. How many treats are there?','["24","26","28","22"]'::jsonb,'24'),
('p630','Christmas','easy','There are 7 stockings with 5 treats in each. How many treats are there?','["35","39","43","31"]'::jsonb,'35'),
('p631','Christmas','medium','A Christmas party has 35 mince pies to share equally between 7 guests. How many does each guest receive?','["5","6","7","4"]'::jsonb,'5'),
('p634','Christmas','medium','A Christmas party has 16 mince pies to share equally between 8 guests. How many does each guest receive?','["2","3","4","1"]'::jsonb,'2'),
('p635','Christmas','hard','A shop sells 8 boxes of ornaments at £8 per box. Everything is reduced by 25%. What is the total price in pounds?','["48","53","58","43"]'::jsonb,'48'),
('p638','Christmas','hard','A shop sells 9 boxes of ornaments at £12 per box. Everything is reduced by 25%. What is the total price in pounds?','["81","89","97","73"]'::jsonb,'81'),
('p639','Christmas','easy','There are 10 stockings with 4 treats in each. How many treats are there?','["40","44","48","36"]'::jsonb,'40'),
('p642','Christmas','easy','There are 11 stockings with 5 treats in each. How many treats are there?','["55","61","67","49"]'::jsonb,'55'),
('p643','Christmas','medium','A Christmas party has 55 mince pies to share equally between 11 guests. How many does each guest receive?','["5","6","7","4"]'::jsonb,'5'),
('p646','Christmas','medium','A Christmas party has 24 mince pies to share equally between 12 guests. How many does each guest receive?','["2","3","4","1"]'::jsonb,'2'),
('p647','Christmas','hard','A shop sells 12 boxes of ornaments at £8 per box. Everything is reduced by 25%. What is the total price in pounds?','["72","79","86","65"]'::jsonb,'72'),
('p649','Christmas','medium','A Christmas party has 39 mince pies to share equally between 13 guests. How many does each guest receive?','["3","4","5","2"]'::jsonb,'3'),
('p650','Christmas','hard','A shop sells 13 boxes of ornaments at £12 per box. Everything is reduced by 25%. What is the total price in pounds?','["117","129","141","105"]'::jsonb,'117'),
('p653','Christmas','hard','A shop sells 14 boxes of ornaments at £16 per box. Everything is reduced by 25%. What is the total price in pounds?','["168","185","202","151"]'::jsonb,'168'),
('p654','Christmas','easy','There are 15 stockings with 5 treats in each. How many treats are there?','["75","83","91","67"]'::jsonb,'75'),
('p657','Christmas','easy','There are 16 stockings with 2 treats in each. How many treats are there?','["32","35","38","29"]'::jsonb,'32'),
('p658','Christmas','medium','A Christmas party has 32 mince pies to share equally between 16 guests. How many does each guest receive?','["2","3","4","1"]'::jsonb,'2'),
('p661','Christmas','medium','A Christmas party has 51 mince pies to share equally between 17 guests. How many does each guest receive?','["3","4","5","2"]'::jsonb,'3'),
('p662','Christmas','hard','A shop sells 17 boxes of ornaments at £12 per box. Everything is reduced by 25%. What is the total price in pounds?','["153","168","183","138"]'::jsonb,'153'),
('p665','Christmas','hard','A shop sells 18 boxes of ornaments at £16 per box. Everything is reduced by 25%. What is the total price in pounds?','["216","238","260","194"]'::jsonb,'216'),
('p666','Christmas','easy','There are 19 stockings with 5 treats in each. How many treats are there?','["95","105","115","85"]'::jsonb,'95'),
('p669','Christmas','easy','There are 20 stockings with 2 treats in each. How many treats are there?','["40","44","48","36"]'::jsonb,'40'),
('p672','Christmas','easy','There are 21 stockings with 3 treats in each. How many treats are there?','["63","69","75","57"]'::jsonb,'63'),
('p673','Christmas','medium','A Christmas party has 63 mince pies to share equally between 21 guests. How many does each guest receive?','["3","4","5","2"]'::jsonb,'3'),
('p676','Christmas','medium','A Christmas party has 88 mince pies to share equally between 22 guests. How many does each guest receive?','["4","5","6","3"]'::jsonb,'4'),
('p677','Christmas','hard','A shop sells 22 boxes of ornaments at £16 per box. Everything is reduced by 25%. What is the total price in pounds?','["264","290","316","238"]'::jsonb,'264'),
('p680','Christmas','hard','A shop sells 23 boxes of ornaments at £20 per box. Everything is reduced by 25%. What is the total price in pounds?','["345","380","415","310"]'::jsonb,'345'),
('p681','Christmas','easy','There are 24 stockings with 2 treats in each. How many treats are there?','["48","53","58","43"]'::jsonb,'48'),
('p684','Christmas','easy','There are 25 stockings with 3 treats in each. How many treats are there?','["75","83","91","67"]'::jsonb,'75'),
('p685','Christmas','medium','A Christmas party has 75 mince pies to share equally between 25 guests. How many does each guest receive?','["3","4","5","2"]'::jsonb,'3'),
('p688','Christmas','medium','A Christmas party has 104 mince pies to share equally between 26 guests. How many does each guest receive?','["4","5","6","3"]'::jsonb,'4'),
('p691','Christmas','medium','A Christmas party has 135 mince pies to share equally between 27 guests. How many does each guest receive?','["5","6","7","4"]'::jsonb,'5'),
('p692','Christmas','hard','A shop sells 27 boxes of ornaments at £20 per box. Everything is reduced by 25%. What is the total price in pounds?','["405","446","487","364"]'::jsonb,'405'),
('p695','Christmas','hard','A shop sells 28 boxes of ornaments at £8 per box. Everything is reduced by 25%. What is the total price in pounds?','["168","185","202","151"]'::jsonb,'168'),
('p696','Christmas','easy','There are 29 stockings with 3 treats in each. How many treats are there?','["87","96","105","78"]'::jsonb,'87'),
('p699','Christmas','easy','There are 30 stockings with 4 treats in each. How many treats are there?','["120","132","144","108"]'::jsonb,'120'),
('p700','Christmas','medium','A Christmas party has 120 mince pies to share equally between 30 guests. How many does each guest receive?','["4","5","6","3"]'::jsonb,'4'),
('p703','Christmas','medium','A Christmas party has 155 mince pies to share equally between 31 guests. How many does each guest receive?','["5","6","7","4"]'::jsonb,'5'),
('p704','Christmas','hard','A shop sells 31 boxes of ornaments at £20 per box. Everything is reduced by 25%. What is the total price in pounds?','["465","512","559","418"]'::jsonb,'465'),
('p707','Christmas','hard','A shop sells 32 boxes of ornaments at £8 per box. Everything is reduced by 25%. What is the total price in pounds?','["192","211","230","173"]'::jsonb,'192'),
('p708','Christmas','easy','There are 33 stockings with 3 treats in each. How many treats are there?','["99","109","119","89"]'::jsonb,'99'),
('p710','Christmas','hard','A shop sells 33 boxes of ornaments at £12 per box. Everything is reduced by 25%. What is the total price in pounds?','["297","327","357","267"]'::jsonb,'297'),
('Sport-0','Sport','easy','How many players start on a football team?','["11","10","9","12"]'::jsonb,'11'),
('Sport-1','Sport','easy','Which sport uses a shuttlecock?','["badminton","Tennis","Squash","Table tennis"]'::jsonb,'badminton'),
('Sport-4','Sport','easy','In tennis, what is the term for zero points?','["love","Nil","Duck","Deuce"]'::jsonb,'love'),
('Sport-6','Sport','medium','How many points is a try worth in rugby union?','["5","3","4","7"]'::jsonb,'5'),
('Sport-8','Sport','medium','In snooker, which colour is worth seven points?','["black","Pink","Blue","Green"]'::jsonb,'black'),
('Sport-11','Sport','medium','How many rings are on the Olympic flag?','["5","4","6","7"]'::jsonb,'5'),
('Sport-12','Sport','hard','How many players are on court for one netball team?','["7","5","6","9"]'::jsonb,'7'),
('Sport-15','Sport','hard','What is the distance of a marathon in kilometres, rounded to one decimal place?','["42.2","40.0","41.2","43.5"]'::jsonb,'42.2'),
('Sport-16','Sport','hard','In fencing, which weapon has a target area covering the whole body?','["epee","Foil","Sabre","Rapier"]'::jsonb,'epee'),
('Sport-18','Sport','easy','How many holes are in a standard full round of golf?','["18","9","12","20"]'::jsonb,'18'),
('Sport-19','Sport','easy','Which sport uses a puck?','["Ice hockey","Basketball","Tennis","Cricket"]'::jsonb,'Ice hockey'),
('Sport-20','Sport','medium','In darts, what is the highest score possible with three darts?','["180","150","170","200"]'::jsonb,'180'),
('Sport-21','Sport','medium','Which sport features a pommel horse?','["Gymnastics","Equestrian","Wrestling","Athletics"]'::jsonb,'Gymnastics'),
('Sport-22','Sport','medium','Which sport uses the terms strike and spare?','["Ten-pin bowling","Football","Tennis","Hockey"]'::jsonb,'Ten-pin bowling'),
('Sport-23','Sport','hard','What is the maximum standard break in snooker?','["147","140","150","155"]'::jsonb,'147'),
('Sport-24','Sport','hard','In cricket, how many balls are normally in an over?','["6","4","5","8"]'::jsonb,'6'),
('Sport-25','Sport','medium','What is the official marathon distance in miles, to one decimal place?','["26.2","24.2","28.2","30.2"]'::jsonb,'26.2'),
('Sport-26','Sport','easy','Which shape is a standard rugby ball?','["Oval","Square","Flat disc","Cube"]'::jsonb,'Oval'),
('Sport-27','Sport','hard','In fencing, which weapon has a target area restricted to the torso?','["Foil","Épée","Sabre","Rapier"]'::jsonb,'Foil'),
('Sport-28','Sport','easy','Which sport uses a bat, a ball and four bases?','["Baseball","Cricket","Rugby","Hockey"]'::jsonb,'Baseball'),
('Sport-29','Sport','medium','In tennis, what is the name of a score of 40–40?','["Deuce","Match point","Love","Tiebreak"]'::jsonb,'Deuce'),
('Sport-30','Sport','medium','Which sport is played with a frisbee-like disc and targets called baskets?','["Disc golf","Darts","Polo","Archery"]'::jsonb,'Disc golf'),
('Sport-31','Sport','medium','In football, what does a yellow card signify?','["Caution","Sending off","Penalty goal","Half-time"]'::jsonb,'Caution'),
('Sport-32','Sport','medium','What is the name for the central area in a cricket ground where the wickets stand?','["Pitch","Court","Rink","Track"]'::jsonb,'Pitch'),
('Sport-33','Sport','hard','Which swimming stroke uses a simultaneous circular movement of the arms over water?','["Butterfly","Backstroke","Front crawl","Sidestroke"]'::jsonb,'Butterfly'),
('Sport-34','Sport','hard','In athletics, which throwing event uses a long spear-like implement?','["Javelin","Discus","Shot put","Hammer"]'::jsonb,'Javelin'),
('Sport-35','Sport','hard','Which sport features a scrum and a lineout?','["Rugby union","Basketball","Field hockey","Cricket"]'::jsonb,'Rugby union'),
('Geography-0','Geography','easy','What is the capital of Italy?','["rome","Milan","Naples","Venice"]'::jsonb,'rome'),
('Geography-2','Geography','easy','Which ocean lies to the west of Britain?','["atlantic","Indian","Pacific","Arctic"]'::jsonb,'atlantic'),
('Geography-4','Geography','easy','What country is shaped like a boot?','["italy","Greece","Spain","Portugal"]'::jsonb,'italy'),
('Geography-6','Geography','medium','What is the capital of Australia?','["canberra","Sydney","Melbourne","Perth"]'::jsonb,'canberra'),
('Geography-8','Geography','medium','Which country is Lisbon the capital of?','["portugal","Spain","Italy","France"]'::jsonb,'portugal'),
('Geography-10','Geography','medium','What is the capital of Switzerland?','["bern","Geneva","Zurich","Basel"]'::jsonb,'bern'),
('Geography-12','Geography','hard','What is the capital of Finland?','["helsinki","Oslo","Stockholm","Tallinn"]'::jsonb,'helsinki'),
('Geography-14','Geography','hard','Which country surrounds the independent state of Lesotho?','["south africa","Namibia","Botswana","Mozambique"]'::jsonb,'south africa'),
('Geography-16','Geography','hard','Which sea lies between Italy and Croatia?','["adriatic","Baltic","Aegean","Black Sea"]'::jsonb,'adriatic'),
('Geography-18','Geography','easy','Which country has the city of Barcelona?','["Spain","Italy","France","Portugal"]'::jsonb,'Spain'),
('Geography-19','Geography','easy','Which ocean separates Britain and North America?','["Atlantic","Pacific","Indian","Arctic"]'::jsonb,'Atlantic'),
('Geography-20','Geography','easy','Which country has a maple leaf on its national flag?','["Canada","Australia","Mexico","Brazil"]'::jsonb,'Canada'),
('Geography-21','Geography','medium','What is the capital of Norway?','["Oslo","Stockholm","Helsinki","Copenhagen"]'::jsonb,'Oslo'),
('Geography-22','Geography','medium','Which country is home to the city of Marrakech?','["Morocco","Egypt","Tunisia","Algeria"]'::jsonb,'Morocco'),
('Geography-23','Geography','medium','In which country would you find the city of Salzburg?','["Austria","Germany","Switzerland","Belgium"]'::jsonb,'Austria'),
('Geography-24','Geography','hard','Which European country has the capital Ljubljana?','["Slovenia","Slovakia","Croatia","Hungary"]'::jsonb,'Slovenia'),
('Geography-25','Geography','hard','What is the capital of New Zealand?','["Wellington","Auckland","Christchurch","Dunedin"]'::jsonb,'Wellington'),
('Geography-26','Geography','medium','Which river flows through Budapest?','["Danube","Rhine","Seine","Thames"]'::jsonb,'Danube'),
('Geography-27','Geography','easy','Which continent contains the Sahara Desert?','["Africa","Asia","Europe","Australia"]'::jsonb,'Africa'),
('Geography-28','Geography','medium','Which country contains the island of Sicily?','["Italy","Greece","Malta","Spain"]'::jsonb,'Italy'),
('Geography-29','Geography','hard','Which country has the city of Porto?','["Portugal","Brazil","Spain","Argentina"]'::jsonb,'Portugal'),
('Geography-30','Geography','easy','Which city is the capital of Wales?','["Cardiff","Swansea","Newport","Bangor"]'::jsonb,'Cardiff'),
('Geography-31','Geography','easy','Which country has the city of Edinburgh?','["Scotland","Wales","Ireland","England"]'::jsonb,'Scotland'),
('Geography-32','Geography','medium','Which river flows through Cairo?','["Nile","Amazon","Thames","Danube"]'::jsonb,'Nile'),
('Geography-33','Geography','medium','Which country is home to Mount Fuji?','["Japan","China","South Korea","India"]'::jsonb,'Japan'),
('Geography-34','Geography','medium','What is the capital city of Finland?','["Helsinki","Oslo","Stockholm","Tallinn"]'::jsonb,'Helsinki'),
('Geography-35','Geography','medium','Which ocean lies between Australia and Africa?','["Indian Ocean","Atlantic Ocean","Pacific Ocean","Arctic Ocean"]'::jsonb,'Indian Ocean'),
('Geography-36','Geography','hard','Which mountain range separates much of France from Spain?','["Pyrenees","Alps","Carpathians","Apennines"]'::jsonb,'Pyrenees'),
('Geography-37','Geography','hard','Which country is bounded by the Gulf of Aqaba and the Dead Sea and has Amman as its capital?','["Jordan","Lebanon","Oman","Kuwait"]'::jsonb,'Jordan'),
('Music-0','Music','easy','Which instrument has six strings in its standard form?','["guitar","Flute","Piano","Trumpet"]'::jsonb,'guitar'),
('Music-2','Music','easy','Which instrument uses a bow and is held under the chin?','["violin","Trumpet","Cello","Clarinet"]'::jsonb,'violin'),
('Music-4','Music','easy','Which instrument has white and black keys?','["piano","Violin","Drums","Flute"]'::jsonb,'piano'),
('Music-6','Music','medium','Which band released the song Bohemian Rhapsody?','["queen","ABBA","The Beatles","Fleetwood Mac"]'::jsonb,'queen'),
('Music-8','Music','medium','Who composed The Four Seasons?','["vivaldi","Bach","Mozart","Beethoven"]'::jsonb,'vivaldi'),
('Music-10','Music','medium','What musical term means gradually getting louder?','["crescendo","Diminuendo","Adagio","Staccato"]'::jsonb,'crescendo'),
('Music-12','Music','hard','Who composed the opera The Magic Flute?','["mozart","Verdi","Wagner","Puccini"]'::jsonb,'mozart'),
('Music-14','Music','hard','Which composer wrote the orchestral suite The Planets?','["holst","Elgar","Britten","Handel"]'::jsonb,'holst'),
('Music-16','Music','hard','Which instrument has the lowest pitch in a standard string quartet?','["cello","Viola","Violin","Double bass"]'::jsonb,'cello'),
('Music-18','Music','easy','Which instrument has black and white keys?','["Piano","Trumpet","Violin","Drums"]'::jsonb,'Piano'),
('Music-19','Music','easy','Which band included John Lennon and Paul McCartney?','["The Beatles","Queen","Oasis","The Who"]'::jsonb,'The Beatles'),
('Music-20','Music','medium','Who sang the original recording of Rocket Man released in 1972?','["Elton John","David Bowie","Rod Stewart","Billy Joel"]'::jsonb,'Elton John'),
('Music-21','Music','medium','Which musical instrument has pipes and is often found in churches?','["Organ","Violin","Cello","Harp"]'::jsonb,'Organ'),
('Music-22','Music','medium','Which composer wrote The Four Seasons?','["Vivaldi","Mozart","Beethoven","Bach"]'::jsonb,'Vivaldi'),
('Music-23','Music','hard','Which singer was known as the King of Pop?','["Michael Jackson","Prince","Elvis Presley","Freddie Mercury"]'::jsonb,'Michael Jackson'),
('Music-24','Music','hard','Which classical composer wrote the opera The Magic Flute?','["Mozart","Verdi","Puccini","Wagner"]'::jsonb,'Mozart'),
('Music-25','Music','medium','Which British band released the album A Night at the Opera in 1975?','["Queen","Genesis","Pink Floyd","Fleetwood Mac"]'::jsonb,'Queen'),
('Music-26','Music','easy','What is a person who leads an orchestra called?','["Conductor","Soloist","Producer","Composer"]'::jsonb,'Conductor'),
('Music-27','Music','hard','How many strings does a standard classical guitar have?','["6","4","5","8"]'::jsonb,'6'),
('Music-28','Music','easy','Which instrument has pedals, strings and is often played by plucking?','["Harp","Clarinet","Trumpet","Timpani"]'::jsonb,'Harp'),
('Music-29','Music','easy','What type of instrument is a saxophone?','["Woodwind","String","Percussion","Keyboard"]'::jsonb,'Woodwind'),
('Music-30','Music','medium','Which band released the song Wonderwall?','["Oasis","Blur","Pulp","Radiohead"]'::jsonb,'Oasis'),
('Music-31','Music','medium','Who is the composer of the ballet Swan Lake?','["Tchaikovsky","Chopin","Brahms","Debussy"]'::jsonb,'Tchaikovsky'),
('Music-32','Music','medium','Which musical features the song Memory performed by the character Grizabella?','["Cats","Les Misérables","Wicked","Hamilton"]'::jsonb,'Cats'),
('Music-33','Music','medium','Which British group released the song Yellow in 2000?','["Coldplay","Keane","Muse","Travis"]'::jsonb,'Coldplay'),
('Music-34','Music','hard','Which composer wrote the orchestral suite The Planets?','["Gustav Holst","Edward Elgar","Ralph Vaughan Williams","Benjamin Britten"]'::jsonb,'Gustav Holst'),
('Music-35','Music','hard','What musical term describes a gradual increase in loudness?','["Crescendo","Diminuendo","Staccato","Legato"]'::jsonb,'Crescendo'),
('Music-36','Music','hard','Which instrument traditionally uses a double reed?','["Oboe","Flute","Trumpet","Clarinet"]'::jsonb,'Oboe'),
('Film-0','Film','easy','What is the name of the cowboy toy in Toy Story?','["woody","Buzz","Rex","Andy"]'::jsonb,'woody'),
('Film-2','Film','easy','What is the name of the snowman in Frozen?','["olaf","Sven","Kristoff","Hans"]'::jsonb,'olaf'),
('Film-5','Film','easy','Which fictional spy is known as 007?','["james bond","Jason Bourne","Ethan Hunt","Sherlock Holmes"]'::jsonb,'james bond'),
('Film-6','Film','medium','Who directed Jurassic Park (1993)?','["spielberg","George Lucas","Ridley Scott","James Cameron"]'::jsonb,'spielberg'),
('Film-8','Film','medium','Which film features the character Marty McFly?','["back to the future","Ghostbusters","The Goonies","E.T."]'::jsonb,'back to the future'),
('Film-10','Film','medium','Who plays Indiana Jones in Raiders of the Lost Ark?','["harrison ford","Tom Cruise","Brad Pitt","Sean Connery"]'::jsonb,'harrison ford'),
('Film-12','Film','hard','Who directed the 2001 film The Lord of the Rings: The Fellowship of the Ring?','["peter jackson","Steven Spielberg","Christopher Nolan","Ridley Scott"]'::jsonb,'peter jackson'),
('Film-14','Film','hard','Which actor played Gandalf in Peter Jackson’s Lord of the Rings trilogy?','["ian mckellen","Patrick Stewart","Christopher Lee","Michael Gambon"]'::jsonb,'ian mckellen'),
('Film-16','Film','hard','Which 1975 film is about a great white shark?','["jaws","The Deep","Orca","Piranha"]'::jsonb,'jaws'),
('Film-18','Film','easy','Which film series features a character called Buzz Lightyear?','["Toy Story","Cars","Shrek","Ice Age"]'::jsonb,'Toy Story'),
('Film-19','Film','easy','What is the name of Simba''s father in The Lion King?','["Mufasa","Scar","Timon","Pumbaa"]'::jsonb,'Mufasa'),
('Film-20','Film','medium','In which film does Dorothy travel to Oz?','["The Wizard of Oz","Mary Poppins","Peter Pan","The Sound of Music"]'::jsonb,'The Wizard of Oz'),
('Film-21','Film','medium','Which actor played the title character in Forrest Gump?','["Tom Hanks","Tom Cruise","Robin Williams","Jim Carrey"]'::jsonb,'Tom Hanks'),
('Film-22','Film','medium','Which fictional detective lives at 221B Baker Street?','["Sherlock Holmes","Hercule Poirot","Columbo","Inspector Morse"]'::jsonb,'Sherlock Holmes'),
('Film-23','Film','hard','Which director made the 1979 science-fiction film Alien?','["Ridley Scott","James Cameron","George Lucas","Steven Spielberg"]'::jsonb,'Ridley Scott'),
('Film-24','Film','hard','Who voiced Woody in the original English-language Toy Story?','["Tom Hanks","Tim Allen","Billy Crystal","Robin Williams"]'::jsonb,'Tom Hanks'),
('Film-25','Film','medium','Which film features the fictional town of Hill Valley?','["Back to the Future","Ghostbusters","Jaws","The Goonies"]'::jsonb,'Back to the Future'),
('Film-26','Film','easy','Which film features a flying nanny named Mary Poppins?','["Mary Poppins","Matilda","Annie","Oliver!"]'::jsonb,'Mary Poppins'),
('Film-27','Film','hard','Which film revolves around the fictional newspaper magnate Charles Foster Kane?','["Citizen Kane","Casablanca","Vertigo","The Maltese Falcon"]'::jsonb,'Citizen Kane'),
('Film-28','Film','easy','Which animated film features a fish searching for his son Nemo?','["Finding Nemo","Moana","Ratatouille","Up"]'::jsonb,'Finding Nemo'),
('Film-29','Film','easy','Which film features a magical flying carpet and a character called Jasmine?','["Aladdin","Mulan","Cinderella","Brave"]'::jsonb,'Aladdin'),
('Film-30','Film','medium','Which film features the fictional theme park full of cloned dinosaurs?','["Jurassic Park","King Kong","The Lost World of Atlantis","Planet of the Apes"]'::jsonb,'Jurassic Park'),
('Film-31','Film','medium','What is the name of the family in the animated film The Incredibles?','["Parr","Banks","Griffin","Simpson"]'::jsonb,'Parr'),
('Film-32','Film','medium','Which character is played by Daniel Radcliffe in the main film series based on J.K. Rowling''s novels?','["Harry Potter","Ron Weasley","Draco Malfoy","Neville Longbottom"]'::jsonb,'Harry Potter'),
('Film-33','Film','medium','Which film is set in the fictional African nation of Wakanda?','["Black Panther","Iron Man","Captain Marvel","Doctor Strange"]'::jsonb,'Black Panther'),
('Film-34','Film','hard','Which film features a computer-simulated world and a character named Neo?','["The Matrix","Inception","Tron","Blade Runner"]'::jsonb,'The Matrix'),
('Film-35','Film','hard','Which director made the film E.T. the Extra-Terrestrial?','["Steven Spielberg","George Lucas","Robert Zemeckis","Tim Burton"]'::jsonb,'Steven Spielberg'),
('Film-36','Film','hard','In which film does a character called Andy Dufresne escape from prison?','["The Shawshank Redemption","The Green Mile","Escape from Alcatraz","Papillon"]'::jsonb,'The Shawshank Redemption'),
('Film-37','Film','hard','Which film features the fictional detective Benoit Blanc investigating a novelist''s death?','["Knives Out","Clue","Murder on the Orient Express","Gosford Park"]'::jsonb,'Knives Out'),
('General knowledge-0','General knowledge','easy','What colour is the cross on the flag of England?','["Red","Blue","Green","Yellow"]'::jsonb,'Red'),
('General knowledge-1','General knowledge','easy','How many sides does a hexagon have?','["6","5","7","8"]'::jsonb,'6'),
('General knowledge-2','General knowledge','easy','Which instrument has a bow and four strings?','["Violin","Trumpet","Flute","Drum"]'::jsonb,'Violin'),
('General knowledge-3','General knowledge','medium','What is the name for a word that reads the same backwards and forwards?','["Palindrome","Anagram","Synonym","Acronym"]'::jsonb,'Palindrome'),
('General knowledge-4','General knowledge','medium','Which language is traditionally written from right to left?','["Arabic","Spanish","German","Italian"]'::jsonb,'Arabic'),
('General knowledge-5','General knowledge','easy','Which month comes immediately after September?','["October","November","August","December"]'::jsonb,'October'),
('General knowledge-6','General knowledge','medium','What is the Roman numeral for 100?','["C","L","M","D"]'::jsonb,'C'),
('General knowledge-7','General knowledge','hard','How many squares are on a standard chessboard?','["64","48","72","81"]'::jsonb,'64'),
('General knowledge-8','General knowledge','medium','What is the term for a group of three musicians?','["Trio","Quartet","Duo","Quintet"]'::jsonb,'Trio'),
('General knowledge-9','General knowledge','medium','What is the first letter of the Greek alphabet?','["Alpha","Beta","Gamma","Delta"]'::jsonb,'Alpha'),
('General knowledge-10','General knowledge','easy','How many minutes are in two and a half hours?','["150","120","130","180"]'::jsonb,'150'),
('General knowledge-11','General knowledge','hard','Which metal is traditionally represented by the symbol Ag?','["Silver","Gold","Copper","Iron"]'::jsonb,'Silver'),
('General knowledge-12','General knowledge','easy','Which material is traditionally used to make the lenses of spectacles?','["Glass","Wool","Leather","Cardboard"]'::jsonb,'Glass'),
('General knowledge-13','General knowledge','easy','What is the name of the tool used to measure temperature?','["Thermometer","Barometer","Compass","Ruler"]'::jsonb,'Thermometer'),
('General knowledge-14','General knowledge','easy','Which household object is used to remove wrinkles from clothes?','["Iron","Toaster","Kettle","Mixer"]'::jsonb,'Iron'),
('General knowledge-15','General knowledge','easy','What type of animal is often depicted on a traditional weather vane?','["Rooster","Rabbit","Whale","Tiger"]'::jsonb,'Rooster'),
('General knowledge-16','General knowledge','easy','Which colour is created by mixing red and blue paint?','["Purple","Orange","Green","Brown"]'::jsonb,'Purple'),
('General knowledge-17','General knowledge','easy','What is the name of the shape with eight sides?','["Octagon","Pentagon","Heptagon","Decagon"]'::jsonb,'Octagon'),
('General knowledge-18','General knowledge','easy','In the alphabet, which letter comes just before Q?','["P","R","O","S"]'::jsonb,'P'),
('General knowledge-19','General knowledge','easy','What is a collection of maps in book form called?','["Atlas","Dictionary","Almanac","Thesaurus"]'::jsonb,'Atlas'),
('General knowledge-20','General knowledge','easy','What does a beekeeper collect from hives?','["Honey","Silk","Wax paper","Milk"]'::jsonb,'Honey'),
('General knowledge-21','General knowledge','easy','Which instrument is used to determine magnetic north?','["Compass","Thermometer","Stopwatch","Sundial"]'::jsonb,'Compass'),
('General knowledge-22','General knowledge','easy','What is the opposite of transparent?','["Opaque","Elastic","Magnetic","Reflective"]'::jsonb,'Opaque'),
('General knowledge-23','General knowledge','easy','Which material is made by spinning the fibres of a silkworm cocoon?','["Silk","Linen","Cotton","Wool"]'::jsonb,'Silk'),
('General knowledge-24','General knowledge','easy','What is a doctor who specialises in teeth called?','["Dentist","Optician","Podiatrist","Physiotherapist"]'::jsonb,'Dentist'),
('General knowledge-25','General knowledge','easy','Which hand on a traditional analogue clock moves fastest if there are three hands?','["Second hand","Minute hand","Hour hand","All move equally fast"]'::jsonb,'Second hand'),
('General knowledge-26','General knowledge','easy','What is the common name for the punctuation mark at the end of a direct question?','["Question mark","Comma","Colon","Apostrophe"]'::jsonb,'Question mark'),
('General knowledge-27','General knowledge','easy','Which game uses a board, kings, queens and rooks?','["Chess","Dominoes","Ludo","Snakes and ladders"]'::jsonb,'Chess'),
('General knowledge-28','General knowledge','easy','Which writing tool usually contains graphite rather than lead?','["Pencil","Fountain pen","Chalk","Marker pen"]'::jsonb,'Pencil'),
('General knowledge-29','General knowledge','easy','Which part of a tree carries water from the roots towards its leaves?','["Trunk","Flower","Fruit","Seed"]'::jsonb,'Trunk'),
('General knowledge-30','General knowledge','easy','Which natural material is harvested from the bark of an oak to make bottle stoppers?','["Cork","Rubber","Bamboo","Slate"]'::jsonb,'Cork'),
('General knowledge-31','General knowledge','easy','Which letter is used for the Roman numeral five?','["V","X","I","L"]'::jsonb,'V'),
('General knowledge-32','General knowledge','medium','What is the name of a person who studies weather?','["Meteorologist","Geologist","Cartographer","Archaeologist"]'::jsonb,'Meteorologist'),
('General knowledge-33','General knowledge','medium','Which language gave us the greeting bonjour?','["French","Italian","Spanish","Portuguese"]'::jsonb,'French'),
('General knowledge-34','General knowledge','medium','What is the term for a word formed by rearranging the letters of another word?','["Anagram","Palindrome","Antonym","Homophone"]'::jsonb,'Anagram'),
('General knowledge-35','General knowledge','medium','Which profession draws and prepares plans for buildings?','["Architect","Surveyor","Electrician","Plumber"]'::jsonb,'Architect'),
('General knowledge-36','General knowledge','medium','What do the initials DIY stand for?','["Do it yourself","Design it yearly","Draw it yesterday","Drive in Yorkshire"]'::jsonb,'Do it yourself'),
('General knowledge-37','General knowledge','medium','What is a word with the opposite meaning to another called?','["Antonym","Synonym","Acronym","Homonym"]'::jsonb,'Antonym'),
('General knowledge-38','General knowledge','medium','Which common kitchen material is an alloy of iron with chromium and often nickel?','["Stainless steel","Brass","Bronze","Pewter"]'::jsonb,'Stainless steel'),
('General knowledge-39','General knowledge','medium','What is the name given to the study of coins and medals?','["Numismatics","Philately","Geology","Cartography"]'::jsonb,'Numismatics'),
('General knowledge-40','General knowledge','medium','Which device measures atmospheric pressure?','["Barometer","Speedometer","Altimeter","Tachometer"]'::jsonb,'Barometer'),
('General knowledge-41','General knowledge','medium','What is a book of words and their synonyms called?','["Thesaurus","Atlas","Directory","Gazetteer"]'::jsonb,'Thesaurus'),
('General knowledge-42','General knowledge','medium','Which traditional craft involves folding paper into decorative shapes?','["Origami","Macramé","Quilling","Crochet"]'::jsonb,'Origami'),
('General knowledge-43','General knowledge','medium','What name is given to someone who makes or repairs shoes?','["Cobbler","Cooper","Fletcher","Tanner"]'::jsonb,'Cobbler'),
('General knowledge-44','General knowledge','medium','Which gemstone is traditionally associated with a diamond wedding anniversary?','["Diamond","Ruby","Emerald","Sapphire"]'::jsonb,'Diamond'),
('General knowledge-45','General knowledge','medium','In the traditional six-dot braille system, what is the group of dots representing one character called?','["Braille cell","Morse code","Semaphore","Glyph wheel"]'::jsonb,'Braille cell'),
('General knowledge-46','General knowledge','medium','Who would traditionally use a sextant?','["Navigator","Carpenter","Baker","Tailor"]'::jsonb,'Navigator'),
('General knowledge-47','General knowledge','medium','Which metal forms the main component of traditional bronze?','["Copper","Iron","Aluminium","Zinc"]'::jsonb,'Copper'),
('General knowledge-48','General knowledge','medium','Which type of cloud is commonly associated with thunderstorms?','["Cumulonimbus","Cirrus","Stratus","Altostratus"]'::jsonb,'Cumulonimbus'),
('General knowledge-49','General knowledge','medium','What is the scientific name for the study of fossils?','["Palaeontology","Astronomy","Botany","Phonetics"]'::jsonb,'Palaeontology'),
('General knowledge-50','General knowledge','medium','What is the word for a photograph taken from above, using an aircraft or satellite?','["Aerial photograph","Portrait","Panorama","Still life"]'::jsonb,'Aerial photograph'),
('General knowledge-51','General knowledge','medium','Which word describes a word that sounds like another but has a different meaning, such as pair and pear?','["Homophone","Metaphor","Anagram","Acronym"]'::jsonb,'Homophone'),
('General knowledge-52','General knowledge','medium','What is the name of the person who writes a play?','["Playwright","Librettist","Editor","Choreographer"]'::jsonb,'Playwright'),
('General knowledge-53','General knowledge','medium','What kind of object is a djembe?','["Drum","Sword","Vase","Shoe"]'::jsonb,'Drum'),
('General knowledge-54','General knowledge','medium','What is the common name for an aircraft with no engine that relies on rising air?','["Glider","Helicopter","Airship","Hovercraft"]'::jsonb,'Glider'),
('General knowledge-55','General knowledge','hard','What name is given to a person who makes barrels and casks?','["Cooper","Chandler","Fletcher","Cutler"]'::jsonb,'Cooper'),
('General knowledge-56','General knowledge','hard','Which country originated the traditional martial art of capoeira?','["Brazil","China","India","Japan"]'::jsonb,'Brazil'),
('General knowledge-57','General knowledge','hard','Which type of instrument is a theodolite?','["Surveying instrument","Musical instrument","Surgical instrument","Cooking utensil"]'::jsonb,'Surveying instrument'),
('General knowledge-58','General knowledge','hard','What do the letters ISBN identify?','["An individual book edition","A vehicle registration","A bank sort code","A weather station"]'::jsonb,'An individual book edition'),
('General knowledge-59','General knowledge','hard','What is the optical phenomenon in which a distant object appears displaced by layers of hot air?','["Mirage","Eclipse","Parallax","Reflection"]'::jsonb,'Mirage'),
('General knowledge-60','General knowledge','hard','Which substance gives a traditional pencil eraser its elasticity?','["Rubber","Glass","Ceramic","Carbon fibre"]'::jsonb,'Rubber'),
('General knowledge-61','General knowledge','hard','Which traditional craft uses a loom to create cloth?','["Weaving","Pottery","Carving","Engraving"]'::jsonb,'Weaving'),
('General knowledge-62','General knowledge','hard','What is the term for a decorative design made of many small pieces of coloured material?','["Mosaic","Fresco","Etching","Relief"]'::jsonb,'Mosaic'),
('General knowledge-63','General knowledge','hard','What is the name for the practice of collecting postage stamps?','["Philately","Horticulture","Numismatics","Calligraphy"]'::jsonb,'Philately'),
('General knowledge-64','General knowledge','hard','Which branch of mathematics deals with shapes, sizes and angles?','["Geometry","Algebra","Statistics","Calculus"]'::jsonb,'Geometry'),
('General knowledge-65','General knowledge','hard','What is the word for the smallest unit of sound that can distinguish meaning in a language?','["Phoneme","Syllable","Morpheme","Grapheme"]'::jsonb,'Phoneme'),
('General knowledge-66','General knowledge','hard','What is the common name for the process of coating iron with zinc to prevent rust?','["Galvanising","Anodising","Varnishing","Tempering"]'::jsonb,'Galvanising'),
('General knowledge-67','General knowledge','hard','What is the art of beautiful decorative handwriting called?','["Calligraphy","Typography","Lithography","Cartography"]'::jsonb,'Calligraphy'),
('General knowledge-68','General knowledge','hard','What is the term for an instrument that measures wind speed?','["Anemometer","Hygrometer","Seismometer","Voltmeter"]'::jsonb,'Anemometer'),
('General knowledge-69','General knowledge','hard','Which type of lens causes parallel light rays to converge?','["Convex lens","Concave lens","Plane mirror","Prism"]'::jsonb,'Convex lens'),
('General knowledge-70','General knowledge','hard','What is the name for a book about the author''s own life?','["Autobiography","Anthology","Novella","Gazetteer"]'::jsonb,'Autobiography'),
('General knowledge-71','General knowledge','hard','Which material is made from fired clay and traditionally used for roof tiles?','["Terracotta","Plywood","Velvet","Concrete"]'::jsonb,'Terracotta'),
('General knowledge-72','General knowledge','hard','Which geometric solid has six square faces of equal size?','["Cube","Sphere","Cone","Cylinder"]'::jsonb,'Cube'),
('General knowledge-73','General knowledge','hard','What is a word that imitates a sound, such as buzz or hiss, an example of?','["Onomatopoeia","Hyperbole","Metonymy","Alliteration"]'::jsonb,'Onomatopoeia'),
('General knowledge-74','General knowledge','hard','Which instrument measures the depth of the ocean using reflected sound?','["Echo sounder","Spectrometer","Geiger counter","Radar altimeter"]'::jsonb,'Echo sounder'),
('Science-0','Science','easy','Which planet is closest to the Sun?','["Mercury","Mars","Venus","Earth"]'::jsonb,'Mercury'),
('Science-1','Science','easy','What gas do humans breathe in that their bodies need to survive?','["Oxygen","Helium","Hydrogen","Neon"]'::jsonb,'Oxygen'),
('Science-2','Science','easy','What force pulls objects towards the Earth?','["Gravity","Magnetism","Friction","Electricity"]'::jsonb,'Gravity'),
('Science-3','Science','medium','What is the chemical symbol for sodium?','["Na","So","S","N"]'::jsonb,'Na'),
('Science-4','Science','medium','Which organ pumps blood around the body?','["Heart","Liver","Lung","Kidney"]'::jsonb,'Heart'),
('Science-5','Science','medium','How many bones are in a typical adult human skeleton?','["206","196","216","186"]'::jsonb,'206'),
('Science-6','Science','hard','What is the SI unit of electric current?','["Ampere","Volt","Watt","Ohm"]'::jsonb,'Ampere'),
('Science-7','Science','hard','What is the largest moon of Saturn?','["Titan","Europa","Io","Triton"]'::jsonb,'Titan'),
('Science-8','Science','medium','Which planet has the Great Red Spot?','["Jupiter","Saturn","Neptune","Mars"]'::jsonb,'Jupiter'),
('Science-9','Science','easy','What is frozen water called?','["Ice","Steam","Mist","Vapour"]'::jsonb,'Ice'),
('Science-10','Science','medium','What is the process by which plants make sugars using light?','["Photosynthesis","Respiration","Evaporation","Fermentation"]'::jsonb,'Photosynthesis'),
('Science-11','Science','hard','What is the chemical symbol for potassium?','["K","P","Po","Pt"]'::jsonb,'K'),
('Science-12','Science','easy','What part of the eye gives it its colour?','["Iris","Pupil","Retina","Cornea"]'::jsonb,'Iris'),
('Science-13','Science','easy','Which state of matter has a fixed shape and volume?','["Solid","Liquid","Gas","Plasma"]'::jsonb,'Solid'),
('Science-14','Science','medium','Which element is the main component of diamond?','["Carbon","Silicon","Oxygen","Iron"]'::jsonb,'Carbon'),
('Science-15','Science','medium','What is the name of the force that opposes motion between two surfaces?','["Friction","Gravity","Magnetism","Buoyancy"]'::jsonb,'Friction'),
('Science-16','Science','medium','Which organ is primarily responsible for filtering waste from the blood into urine?','["Kidney","Heart","Spleen","Stomach"]'::jsonb,'Kidney'),
('Science-17','Science','medium','What is the name of the change from a gas to a liquid?','["Condensation","Evaporation","Sublimation","Melting"]'::jsonb,'Condensation'),
('Science-18','Science','hard','Which part of a cell contains most of its genetic material in a human cell?','["Nucleus","Ribosome","Cell membrane","Lysosome"]'::jsonb,'Nucleus'),
('Science-19','Science','hard','What is the name of the element with the chemical symbol Hg?','["Mercury","Magnesium","Hydrogen","Helium"]'::jsonb,'Mercury'),
('Science-20','Science','hard','What does DNA stand for?','["Deoxyribonucleic acid","Dinitrogen acid","Deoxyribose nitrate","Diatomic nucleic acid"]'::jsonb,'Deoxyribonucleic acid'),
('Science-21','Science','hard','What is the name of the boundary between Earth''s crust and mantle?','["Mohorovičić discontinuity","Ozone layer","Tropopause","Magnetopause"]'::jsonb,'Mohorovičić discontinuity'),
('Nature-0','Nature','easy','Which animal is known for its black and white stripes?','["Zebra","Giraffe","Leopard","Kangaroo"]'::jsonb,'Zebra'),
('Nature-1','Nature','easy','What is a young frog called?','["Tadpole","Calf","Cub","Chick"]'::jsonb,'Tadpole'),
('Nature-2','Nature','easy','How many legs does a spider have?','["8","6","10","12"]'::jsonb,'8'),
('Nature-3','Nature','medium','What is the largest living land animal?','["African elephant","Hippopotamus","White rhinoceros","Giraffe"]'::jsonb,'African elephant'),
('Nature-4','Nature','medium','Which bird is famous for its ability to hover and fly backwards?','["Hummingbird","Sparrow","Owl","Pigeon"]'::jsonb,'Hummingbird'),
('Nature-5','Nature','medium','What is the name for animals that eat only plants?','["Herbivores","Carnivores","Omnivores","Insectivores"]'::jsonb,'Herbivores'),
('Nature-6','Nature','hard','Which mammal lays eggs?','["Platypus","Koala","Wombat","Sloth"]'::jsonb,'Platypus'),
('Nature-7','Nature','hard','What type of animal is an axolotl?','["Salamander","Fish","Lizard","Turtle"]'::jsonb,'Salamander'),
('Nature-8','Nature','medium','What kind of animal is a narwhal?','["Whale","Shark","Seal","Octopus"]'::jsonb,'Whale'),
('Nature-9','Nature','easy','Which farm animal is typically shorn for wool?','["Sheep","Cow","Pig","Horse"]'::jsonb,'Sheep'),
('Nature-10','Nature','medium','What is the main food of a giant panda?','["Bamboo","Eucalyptus","Grass","Acorns"]'::jsonb,'Bamboo'),
('Nature-11','Nature','hard','What is the name of the pigment that gives leaves their green colour?','["Chlorophyll","Melanin","Carotene","Haemoglobin"]'::jsonb,'Chlorophyll'),
('Nature-12','Nature','easy','Which animal builds dams across rivers?','["Beaver","Badger","Otter","Fox"]'::jsonb,'Beaver'),
('Nature-13','Nature','easy','What is a baby kangaroo called?','["Joey","Fawn","Calf","Kitten"]'::jsonb,'Joey'),
('Nature-14','Nature','easy','Which animal has a long neck and feeds on leaves high in trees?','["Giraffe","Rhino","Elephant","Cheetah"]'::jsonb,'Giraffe'),
('Nature-15','Nature','medium','What kind of animal is a Komodo dragon?','["Lizard","Snake","Bird","Mammal"]'::jsonb,'Lizard'),
('Nature-16','Nature','medium','What is the name of the hard outer covering of a crab?','["Exoskeleton","Feather","Scale","Fur"]'::jsonb,'Exoskeleton'),
('Nature-17','Nature','medium','Which bird is commonly associated with delivering babies in folklore?','["Stork","Pelican","Heron","Swan"]'::jsonb,'Stork'),
('Nature-18','Nature','hard','Which class of animals includes octopuses and squid?','["Cephalopods","Crustaceans","Arachnids","Amphibians"]'::jsonb,'Cephalopods'),
('Nature-19','Nature','hard','What is the name of the process by which an insect changes from larva to adult?','["Metamorphosis","Photosynthesis","Germination","Fermentation"]'::jsonb,'Metamorphosis'),
('Nature-20','Nature','hard','Which tree produces acorns?','["Oak","Ash","Birch","Beech"]'::jsonb,'Oak'),
('Nature-21','Nature','hard','What type of animal is a dugong?','["Marine mammal","Reptile","Ray","Seabird"]'::jsonb,'Marine mammal'),
('Food & drink-0','Food & drink','easy','What fruit is traditionally used to make guacamole?','["Avocado","Pear","Apple","Melon"]'::jsonb,'Avocado'),
('Food & drink-1','Food & drink','easy','Which grain is traditionally used to make popcorn?','["Maize","Wheat","Rice","Barley"]'::jsonb,'Maize'),
('Food & drink-2','Food & drink','easy','What colour is a ripe traditional lemon?','["Yellow","Purple","Red","Blue"]'::jsonb,'Yellow'),
('Food & drink-3','Food & drink','medium','From which country does the dish paella originate?','["Spain","Portugal","Italy","Greece"]'::jsonb,'Spain'),
('Food & drink-4','Food & drink','medium','What type of pastry is traditionally used for profiteroles?','["Choux","Filo","Shortcrust","Puff"]'::jsonb,'Choux'),
('Food & drink-5','Food & drink','medium','Which spice gives many curries a distinctive yellow colour?','["Turmeric","Cinnamon","Paprika","Cloves"]'::jsonb,'Turmeric'),
('Food & drink-6','Food & drink','hard','What is the main ingredient in hummus?','["Chickpeas","Lentils","Butter beans","Cashews"]'::jsonb,'Chickpeas'),
('Food & drink-7','Food & drink','hard','Which cheese is traditionally used in a Greek salad?','["Feta","Cheddar","Stilton","Brie"]'::jsonb,'Feta'),
('Food & drink-8','Food & drink','medium','What is the Italian word for ice cream?','["Gelato","Risotto","Pesto","Biscotti"]'::jsonb,'Gelato'),
('Food & drink-9','Food & drink','easy','What vegetable is commonly mashed to accompany bangers?','["Potato","Carrot","Cucumber","Pepper"]'::jsonb,'Potato'),
('Food & drink-10','Food & drink','medium','Which country is associated with the dish sushi?','["Japan","Thailand","India","Vietnam"]'::jsonb,'Japan'),
('Food & drink-11','Food & drink','hard','What is the name for clarified butter commonly used in Indian cooking?','["Ghee","Tahini","Miso","Tofu"]'::jsonb,'Ghee'),
('Food & drink-12','Food & drink','easy','Which fruit is dried to make a raisin?','["Grape","Plum","Apricot","Fig"]'::jsonb,'Grape'),
('Food & drink-13','Food & drink','easy','Which nut is the main ingredient of marzipan?','["Almond","Cashew","Hazelnut","Walnut"]'::jsonb,'Almond'),
('Food & drink-14','Food & drink','medium','Which country is associated with the dish moussaka?','["Greece","Norway","Mexico","Japan"]'::jsonb,'Greece'),
('Food & drink-15','Food & drink','medium','What type of fruit is a clementine?','["Citrus fruit","Berry","Stone fruit","Melon"]'::jsonb,'Citrus fruit'),
('Food & drink-16','Food & drink','medium','What is the main ingredient in traditional falafel?','["Chickpeas or broad beans","Potatoes","Rice","Wheat flour"]'::jsonb,'Chickpeas or broad beans'),
('Food & drink-17','Food & drink','medium','What is the name of a soup made mainly with onions and topped with bread and melted cheese?','["French onion soup","Minestrone","Gazpacho","Clam chowder"]'::jsonb,'French onion soup'),
('Food & drink-18','Food & drink','hard','Which spice is made from the dried stigmas of a crocus flower?','["Saffron","Nutmeg","Cardamom","Cumin"]'::jsonb,'Saffron'),
('Food & drink-19','Food & drink','hard','Which fermented cabbage dish is associated with German cuisine?','["Sauerkraut","Kimchi","Coleslaw","Ratatouille"]'::jsonb,'Sauerkraut'),
('Food & drink-20','Food & drink','hard','What is the name of the Italian dessert made from coffee-soaked ladyfingers and mascarpone?','["Tiramisu","Panna cotta","Cannoli","Zabaglione"]'::jsonb,'Tiramisu'),
('Food & drink-21','Food & drink','hard','Which cheese is traditionally used to make a classic Swiss fondue along with other cheeses?','["Gruyère","Stilton","Halloumi","Feta"]'::jsonb,'Gruyère'),
('History-0','History','easy','Who was the first person to walk on the Moon?','["Neil Armstrong","Buzz Aldrin","Yuri Gagarin","Michael Collins"]'::jsonb,'Neil Armstrong'),
('History-1','History','easy','Which famous ship sank on its maiden voyage in 1912?','["Titanic","Lusitania","Britannic","Mayflower"]'::jsonb,'Titanic'),
('History-2','History','medium','Who was the British monarch immediately before Elizabeth II?','["George VI","George V","Edward VII","William IV"]'::jsonb,'George VI'),
('History-3','History','medium','In which century did the Battle of Hastings take place?','["11th","10th","12th","13th"]'::jsonb,'11th'),
('History-4','History','medium','Who invented the World Wide Web?','["Tim Berners-Lee","Steve Jobs","Bill Gates","Alan Turing"]'::jsonb,'Tim Berners-Lee'),
('History-5','History','hard','In which year did the Berlin Wall fall?','["1989","1979","1991","1995"]'::jsonb,'1989'),
('History-6','History','hard','Which ancient civilisation built Machu Picchu?','["Inca","Roman","Maya","Egyptian"]'::jsonb,'Inca'),
('History-7','History','medium','Which city hosted the first modern Olympic Games in 1896?','["Athens","Paris","London","Rome"]'::jsonb,'Athens'),
('History-8','History','easy','Which monarch was known as the Virgin Queen?','["Elizabeth I","Victoria","Mary I","Anne"]'::jsonb,'Elizabeth I'),
('History-9','History','medium','Who was the first woman to fly solo across the Atlantic Ocean?','["Amelia Earhart","Amy Johnson","Valentina Tereshkova","Bessie Coleman"]'::jsonb,'Amelia Earhart'),
('History-10','History','hard','What is the name of the document signed at Runnymede in 1215?','["Magna Carta","Domesday Book","Bill of Rights","Act of Union"]'::jsonb,'Magna Carta'),
('History-11','History','medium','Which ancient people built Hadrian''s Wall?','["Romans","Vikings","Saxons","Greeks"]'::jsonb,'Romans'),
('History-12','History','easy','Which ancient civilisation built the pyramids at Giza?','["Egyptians","Romans","Vikings","Persians"]'::jsonb,'Egyptians'),
('History-13','History','medium','What was the name of the first artificial satellite placed in orbit in 1957?','["Sputnik 1","Apollo 11","Vostok 1","Explorer 10"]'::jsonb,'Sputnik 1'),
('History-14','History','medium','Which English king had six wives?','["Henry VIII","Henry V","Edward VI","Charles I"]'::jsonb,'Henry VIII'),
('History-15','History','medium','Who was the first woman to serve as British prime minister?','["Margaret Thatcher","Theresa May","Queen Victoria","Florence Nightingale"]'::jsonb,'Margaret Thatcher'),
('History-16','History','medium','Which famous nurse is associated with the Crimean War?','["Florence Nightingale","Mary Anning","Ada Lovelace","Marie Curie"]'::jsonb,'Florence Nightingale'),
('History-17','History','hard','Which ancient city was buried by the eruption of Vesuvius in AD 79?','["Pompeii","Athens","Troy","Carthage"]'::jsonb,'Pompeii'),
('History-18','History','hard','Who led the Norman conquest of England in 1066?','["William the Conqueror","Harold Godwinson","Alfred the Great","Richard I"]'::jsonb,'William the Conqueror'),
('History-19','History','hard','Which English scientist developed the first widely used smallpox vaccine?','["Edward Jenner","Isaac Newton","Joseph Lister","Alexander Fleming"]'::jsonb,'Edward Jenner'),
('History-20','History','hard','Which document recorded landholding in England following a survey ordered by William I?','["Domesday Book","Magna Carta","Book of Kells","Bay Psalm Book"]'::jsonb,'Domesday Book'),
('History-21','History','hard','Which ancient structure in Rome was used for public spectacles and gladiatorial events?','["Colosseum","Pantheon","Forum of Trajan","Circus of Maxentius"]'::jsonb,'Colosseum') on conflict(id) do update set category=excluded.category,level=excluded.level,prompt=excluded.prompt,options=excluded.options,answer=excluded.answer;
insert into public.family_question_seen(profile_hash,question_id,seen_at) select z.profile_hash,q.fact_key,max(z.seen_at) from public.family_question_seen z join public.family_question_catalog q on q.id=z.question_id where q.fact_key<>q.id group by z.profile_hash,q.fact_key on conflict(profile_hash,question_id) do update set seen_at=greatest(family_question_seen.seen_at,excluded.seen_at);
create function public.family_question_scope(cat text,diff text,choice_only boolean) returns text
language sql immutable security invoker set search_path='' as $$ select cat||'|'||diff||'|'||case when choice_only then 'choice' else 'all' end $$;
create function public.family_question_refresh(ph text,cat text,diff text,choice_only boolean) returns timestamptz
language plpgsql security invoker set search_path='' as $$
declare sk text:=public.family_question_scope(cat,diff,choice_only); baseline timestamptz;
begin
 if cat is null or diff not in ('mixed','easy','medium','hard') then raise exception 'Invalid question filter';end if;
 select started_at into baseline from public.family_question_cycles where profile_hash=ph and scope=sk;
 baseline:=coalesce(baseline,'epoch'::timestamptz);
 if exists(select 1 from public.family_question_catalog q where q.active and (cat='Mixed' or q.category=cat) and (diff='mixed' or q.level=diff) and (not choice_only or q.choice))
 and not exists(select 1 from public.family_question_catalog q where q.active and (cat='Mixed' or q.category=cat) and (diff='mixed' or q.level=diff) and (not choice_only or q.choice) and not exists(select 1 from public.family_question_seen z where z.profile_hash=ph and z.question_id=q.id and z.seen_at>baseline)) then
  baseline:=clock_timestamp();
  insert into public.family_question_cycles(profile_hash,scope,started_at) values(ph,sk,baseline) on conflict(profile_hash,scope) do update set started_at=excluded.started_at;
 end if;
 return baseline;
end;$$;
create function public.family_question_record(ph text,qid text,cat text,diff text,choice_only boolean,eventid text default null) returns void
language plpgsql security invoker set search_path='' as $$
declare fid text;
begin
 select coalesce(fact_key,id) into fid from public.family_question_catalog where id=qid;
 if fid is null then raise exception 'Unknown question';end if;
 if eventid is not null and exists(select 1 from public.family_question_seen z where z.profile_hash=ph and z.question_id=fid and z.last_event=eventid) then return;end if;
 perform public.family_question_refresh(ph,cat,diff,choice_only);
 insert into public.family_question_seen(profile_hash,question_id,seen_at,last_event) values(ph,fid,clock_timestamp(),eventid) on conflict(profile_hash,question_id) do update set seen_at=excluded.seen_at,last_event=excluded.last_event;
end;$$;
create or replace function public.family_question_counts(hashes text[],cat text,diff text,choice_only boolean) returns jsonb
language plpgsql security invoker set search_path='' as $$
declare result jsonb; ph text; sk text:=public.family_question_scope(cat,diff,choice_only);
begin
 if cat is null or diff not in ('mixed','easy','medium','hard') then raise exception 'Invalid question filter';end if;
 foreach ph in array hashes loop perform public.family_question_refresh(ph,cat,diff,choice_only);end loop;
 select coalesce(jsonb_object_agg(question_id,n),'{}') into result from (
 select z.question_id,count(*) n from public.family_question_seen z join public.family_question_catalog q on q.id=z.question_id
 left join public.family_question_cycles cy on cy.profile_hash=z.profile_hash and cy.scope=sk
 where q.active and z.profile_hash=any(hashes) and z.seen_at>coalesce(cy.started_at,'epoch'::timestamptz) and (cat='Mixed' or q.category=cat) and (diff='mixed' or q.level=diff) and (not choice_only or q.choice) group by z.question_id) x;
 return result;
end;$$;
create function public.family_question_recent(hashes text[]) returns jsonb language sql stable security invoker set search_path='' as $$
select coalesce(jsonb_agg(question_id order by last_seen desc),'[]') from (select z.question_id,max(z.seen_at) last_seen from public.family_question_seen z join public.family_question_catalog q on q.id=z.question_id where q.active and z.profile_hash=any(hashes) group by z.question_id order by last_seen desc limit 6) r
$$;
create function public.family_question_profile(ph text) returns jsonb language sql stable security invoker set search_path='' as $$
select jsonb_build_object('seen',coalesce((select jsonb_agg(z.question_id) from public.family_question_seen z join public.family_question_catalog q on q.id=z.question_id where z.profile_hash=ph and q.active),'[]'),'dates',coalesce((select jsonb_object_agg(z.question_id,floor(extract(epoch from z.seen_at)*1000000)) from public.family_question_seen z join public.family_question_catalog q on q.id=z.question_id where z.profile_hash=ph and q.active),'{}'),'cycles',coalesce((select jsonb_object_agg(scope,floor(extract(epoch from started_at)*1000000)) from public.family_question_cycles where profile_hash=ph),'{}'),'recent',public.family_question_recent(array[ph]))
$$;
create function public.family_question_group(hashes text[],cat text,diff text) returns jsonb
language plpgsql security invoker set search_path='' as $$
declare counts jsonb; people jsonb:='[]'; ph text; sk text:=public.family_question_scope(cat,diff,false); baseline timestamptz; ids jsonb; ages jsonb;
begin
 counts:=public.family_question_counts(hashes,cat,diff,false);
 foreach ph in array hashes loop
  select started_at into baseline from public.family_question_cycles where profile_hash=ph and scope=sk;
  select coalesce(jsonb_agg(z.question_id),'[]') into ids from public.family_question_seen z join public.family_question_catalog q on q.id=z.question_id where q.active and z.profile_hash=ph and z.seen_at>coalesce(baseline,'epoch'::timestamptz) and (cat='Mixed' or q.category=cat) and (diff='mixed' or q.level=diff);
  people:=people||jsonb_build_array(jsonb_build_object('seen',ids,'recent',public.family_question_recent(array[ph])));
 end loop;
 select coalesce(jsonb_object_agg(question_id,age),'{}') into ages from (select question_id,floor(extract(epoch from max(seen_at))*1000000) age from public.family_question_seen where profile_hash=any(hashes) group by question_id) t;
 return jsonb_build_object('counts',counts,'players',people,'recent',public.family_question_recent(hashes),'ages',ages);
end;$$;
revoke execute on function public.family_question_scope(text,text,boolean),public.family_question_refresh(text,text,text,boolean),public.family_question_record(text,text,text,text,boolean,text),public.family_question_counts(text[],text,text,boolean),public.family_question_recent(text[]),public.family_question_profile(text),public.family_question_group(text[],text,text) from public,anon,authenticated;
grant execute on function public.family_question_scope(text,text,boolean),public.family_question_refresh(text,text,text,boolean),public.family_question_record(text,text,text,text,boolean,text),public.family_question_counts(text[],text,text,boolean),public.family_question_recent(text[]),public.family_question_profile(text),public.family_question_group(text[],text,text) to service_role;
create or replace function public.family_speed_deck(settings text,hashes text[]) returns jsonb
language plpgsql security invoker set search_path='' as $$
declare cfg jsonb:=settings::jsonb; n int; duration int; deck jsonb:='[]'; counts jsonb; groups jsonb:='{}'; levels_used jsonb:='{}'; recent jsonb;
 lastq public.family_question_catalog%rowtype; picked public.family_question_catalog%rowtype; i int; maths_used int:=0; maths_limit int;
begin
 n:=(cfg->>'length')::int;duration:=(cfg->>'seconds')::int;
 if n is null or n not between 2 and 20 or duration is null or duration not in (5,10,15,20,30,45,60) or coalesce(cfg->>'variant','') not in ('fast','buzzer','gamble','survival','bingo') or coalesce(cfg->>'difficulty','') not in ('mixed','easy','medium','hard') or coalesce(cfg->>'category','')='' then raise exception 'Invalid speed quiz settings'; end if;
 if cfg->>'variant'='bingo' and (n<9 or coalesce(cfg->>'bingoGoal','line') not in ('line','full')) then raise exception 'Bingo needs at least nine questions';end if;
 counts:=public.family_question_counts(hashes,cfg->>'category',cfg->>'difficulty',true);
 recent:=public.family_question_recent(hashes);select * into lastq from public.family_question_catalog where id=recent->>0;
 maths_limit:=greatest(1,n/12);
 for i in 1..n loop
  select b.* into picked from public.family_question_catalog b join public.family_speed_questions q on q.id=b.id
  where b.active and b.choice and (cfg->>'category'='Mixed' or b.category=cfg->>'category') and (cfg->>'difficulty'='mixed' or b.level=cfg->>'difficulty') and not(deck ? b.id)
  order by coalesce((counts->>b.id)::int,0),
   case when cfg->>'category'='Mixed' and maths_used>=maths_limit and b.maths then 1 else 0 end,
   case when (lastq.maths and b.maths) or b.subject=lastq.subject then 1 else 0 end,
   case when cfg->>'category'='Mixed' and b.category=lastq.category then 1 when cfg->>'category'<>'Mixed' and b.subtopic=lastq.subtopic then 1 else 0 end,
   case when exists(select 1 from public.family_question_catalog r where r.id in (select jsonb_array_elements_text(recent)) and r.subject=b.subject) then 1 else 0 end,
   (case when cfg->>'category'='Mixed' then (b.weight*i-coalesce((groups->>b.bucket)::int,0))*5 else 0 end
    +case when cfg->>'difficulty'='mixed' then (i/3.0-coalesce((levels_used->>b.level)::int,0))*.7 else 0 end
    +case when lastq.level<>b.level then .1 else 0 end) desc,
   coalesce((select max(z.seen_at) from public.family_question_seen z where z.question_id=b.id and z.profile_hash=any(hashes)),'epoch'::timestamptz),random() limit 1;
  if not found then raise exception 'Not enough multiple-choice questions for these settings. Choose Mixed or fewer questions.';end if;
  deck:=deck||jsonb_build_array(picked.id);
  groups:=jsonb_set(groups,array[picked.bucket],to_jsonb(coalesce((groups->>picked.bucket)::int,0)+1));
  levels_used:=jsonb_set(levels_used,array[picked.level],to_jsonb(coalesce((levels_used->>picked.level)::int,0)+1));
  if picked.maths then maths_used:=maths_used+1;end if;
  recent:=jsonb_build_array(picked.id)||coalesce(recent,'[]');recent:=recent-6;
  lastq:=picked;
 end loop;
 return jsonb_build_object('deck',deck,'idx',-1,'phase','idle','answers','{}'::jsonb,'turn',null,'turn_until',null);
end;$$;
revoke execute on function public.family_speed_deck(text,text[]) from public,anon,authenticated;
grant execute on function public.family_speed_deck(text,text[]) to service_role;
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
 if act in ('questions_seen','question_mark','question_import') then
  if not exists(select 1 from public.family_profiles where id_hash=h) then raise exception 'Profile not found';end if;
  if act='question_mark' then
   if length(coalesce(p->>'event',''))>180 then raise exception 'Invalid question event';end if;
   perform public.family_question_record(h,p->>'id',coalesce(p->>'category','Mixed'),coalesce(p->>'difficulty','mixed'),false,p->>'event');
   return jsonb_build_object('saved',true);
  elsif act='question_import' then
   if jsonb_typeof(p->'ids')<>'array' or jsonb_array_length(p->'ids')>1500 then raise exception 'Invalid question memory';end if;
   insert into public.family_question_seen(profile_hash,question_id,seen_at) select distinct h,coalesce(q.fact_key,q.id),clock_timestamp() from jsonb_array_elements_text(p->'ids') x join public.family_question_catalog q on q.id=x on conflict do nothing;
   return jsonb_build_object('saved',true);
  end if;
  return public.family_question_profile(h);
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
  return public.family_question_group(array(select value->>'hash' from jsonb_each(s.players) order by key::int),p->>'category',p->>'difficulty');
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
  perform public.family_question_record(value->>'hash',q.id,cfg->>'category',cfg->>'difficulty',true,c||':'||s.generation||':'||s.round_no||':'||i) from jsonb_each(s.players) where (value->>'profile')::boolean;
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
