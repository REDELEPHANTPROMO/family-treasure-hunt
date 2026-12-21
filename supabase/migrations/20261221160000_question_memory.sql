create table public.family_question_catalog (id text primary key,category text not null,level text not null,choice boolean not null);
create table public.family_question_seen (profile_hash text not null references public.family_profiles(id_hash) on delete cascade, question_id text not null references public.family_question_catalog(id), seen_at timestamptz not null default now(),primary key(profile_hash,question_id));
alter table public.family_question_catalog enable row level security;
alter table public.family_question_seen enable row level security;
revoke all on public.family_question_catalog,public.family_question_seen from public,anon,authenticated;
grant select on public.family_question_catalog to service_role;
grant select,insert,delete on public.family_question_seen to service_role;
insert into public.family_question_catalog(id,category,level,choice) values
('p0','Riddles & puzzles','easy',false),
('p1','Riddles & puzzles','easy',false),
('p2','Riddles & puzzles','easy',false),
('p3','Riddles & puzzles','easy',false),
('p4','Riddles & puzzles','easy',false),
('p5','Riddles & puzzles','easy',false),
('p6','Riddles & puzzles','easy',true),
('p7','Riddles & puzzles','easy',false),
('p8','Riddles & puzzles','easy',false),
('p9','Riddles & puzzles','easy',false),
('p10','Riddles & puzzles','medium',false),
('p11','Riddles & puzzles','medium',false),
('p12','Riddles & puzzles','medium',false),
('p13','Riddles & puzzles','medium',true),
('p14','Riddles & puzzles','medium',false),
('p15','Riddles & puzzles','medium',false),
('p16','Riddles & puzzles','medium',false),
('p17','Riddles & puzzles','medium',true),
('p18','Riddles & puzzles','medium',false),
('p19','Riddles & puzzles','medium',false),
('p20','Riddles & puzzles','hard',true),
('p21','Riddles & puzzles','hard',false),
('p22','Riddles & puzzles','hard',false),
('p23','Riddles & puzzles','hard',false),
('p24','Riddles & puzzles','hard',false),
('p25','Riddles & puzzles','hard',true),
('p26','Riddles & puzzles','hard',false),
('p27','Riddles & puzzles','hard',false),
('p28','Riddles & puzzles','hard',true),
('p29','Riddles & puzzles','medium',false),
('p30','Riddles & puzzles','medium',false),
('p31','Riddles & puzzles','hard',false),
('p32','Riddles & puzzles','easy',false),
('p33','Riddles & puzzles','medium',true),
('p34','Riddles & puzzles','hard',false),
('p35','Riddles & puzzles','easy',false),
('p36','Riddles & puzzles','medium',true),
('p37','Riddles & puzzles','hard',true),
('p38','Riddles & puzzles','easy',false),
('p39','Riddles & puzzles','medium',false),
('p40','Christmas','easy',false),
('p41','Christmas','easy',true),
('p42','Christmas','easy',true),
('p43','Christmas','easy',false),
('p44','Christmas','easy',true),
('p45','Christmas','easy',false),
('p46','Christmas','easy',false),
('p47','Christmas','easy',false),
('p48','Christmas','easy',true),
('p49','Christmas','easy',false),
('p50','Christmas','easy',false),
('p51','Christmas','easy',false),
('p52','Christmas','easy',false),
('p53','Christmas','easy',false),
('p54','Christmas','easy',true),
('p55','Christmas','medium',true),
('p56','Christmas','medium',true),
('p57','Christmas','medium',false),
('p58','Christmas','medium',false),
('p59','Christmas','medium',true),
('p60','Christmas','medium',true),
('p61','Christmas','medium',false),
('p62','Christmas','medium',false),
('p63','Christmas','medium',true),
('p64','Christmas','medium',false),
('p65','Christmas','medium',false),
('p66','Christmas','medium',false),
('p67','Christmas','medium',false),
('p68','Christmas','medium',false),
('p69','Christmas','medium',false),
('p70','Christmas','hard',false),
('p71','Christmas','hard',true),
('p72','Christmas','hard',false),
('p73','Christmas','hard',false),
('p74','Christmas','hard',false),
('p75','Christmas','hard',true),
('p76','Christmas','hard',false),
('p77','Christmas','hard',true),
('p78','Christmas','hard',false),
('p79','Christmas','hard',false),
('p80','Christmas','hard',false),
('p81','Christmas','medium',false),
('p82','Christmas','easy',false),
('p83','Christmas','medium',false),
('p84','Christmas','easy',false),
('p85','Christmas','medium',false),
('p86','Christmas','medium',false),
('p87','Christmas','easy',true),
('p88','Christmas','hard',false),
('p89','Christmas','medium',true),
('p90','Christmas','easy',false),
('p91','General knowledge','easy',true),
('p92','General knowledge','easy',false),
('p93','General knowledge','easy',true),
('p94','General knowledge','easy',true),
('p95','General knowledge','easy',false),
('p96','General knowledge','easy',false),
('p97','General knowledge','easy',false),
('p98','General knowledge','easy',false),
('p99','General knowledge','easy',false),
('p100','General knowledge','easy',false),
('p101','General knowledge','medium',true),
('p102','General knowledge','medium',false),
('p103','General knowledge','medium',false),
('p104','General knowledge','medium',true),
('p105','General knowledge','medium',false),
('p106','General knowledge','medium',true),
('p107','General knowledge','medium',false),
('p108','General knowledge','medium',false),
('p109','General knowledge','medium',false),
('p110','General knowledge','medium',false),
('p111','General knowledge','hard',false),
('p112','General knowledge','hard',true),
('p113','General knowledge','hard',true),
('p114','General knowledge','hard',false),
('p115','General knowledge','hard',true),
('p116','General knowledge','hard',true),
('p117','General knowledge','hard',false),
('p118','General knowledge','hard',false),
('p119','General knowledge','hard',false),
('p120','General knowledge','hard',true),
('p121','Christmas','easy',false),
('p122','Christmas','easy',false),
('p123','Christmas','easy',false),
('p124','Christmas','easy',false),
('p125','Christmas','medium',false),
('p126','Christmas','easy',false),
('p127','Christmas','medium',false),
('p128','Christmas','medium',false),
('p129','Christmas','easy',false),
('p130','Christmas','hard',false),
('p131','Christmas','medium',false),
('p132','Christmas','medium',false),
('p133','Christmas','hard',false),
('p134','Christmas','medium',false),
('p135','Christmas','medium',false),
('p136','Christmas','medium',false),
('p137','Christmas','medium',false),
('p138','Christmas','medium',false),
('p139','Christmas','medium',false),
('p140','Christmas','hard',false),
('p141','Secret codes','medium',false),
('p142','Secret codes','easy',false),
('p143','Secret codes','hard',false),
('p144','Secret codes','medium',false),
('p145','Secret codes','hard',false),
('p146','Secret codes','medium',false),
('p147','Secret codes','medium',false),
('p148','Secret codes','easy',false),
('p149','Secret codes','hard',false),
('p150','Secret codes','medium',false),
('p151','Secret codes','hard',false),
('p152','Secret codes','medium',false),
('p153','Secret codes','medium',false),
('p154','Secret codes','easy',false),
('p155','Secret codes','hard',false),
('p156','Secret codes','medium',false),
('p157','Secret codes','hard',false),
('p158','Secret codes','medium',false),
('p159','Secret codes','medium',false),
('p160','Secret codes','easy',false),
('p161','Secret codes','hard',false),
('p162','Secret codes','medium',false),
('p163','Secret codes','hard',false),
('p164','Secret codes','medium',false),
('p165','Secret codes','medium',false),
('p166','Secret codes','easy',false),
('p167','Secret codes','hard',false),
('p168','Secret codes','medium',false),
('p169','Secret codes','hard',false),
('p170','Secret codes','medium',false),
('p171','Secret codes','medium',false),
('p172','Secret codes','easy',false),
('p173','Secret codes','hard',false),
('p174','Secret codes','medium',false),
('p175','Secret codes','hard',false),
('p176','Secret codes','medium',false),
('p177','Secret codes','medium',false),
('p178','Secret codes','easy',false),
('p179','Secret codes','hard',false),
('p180','Secret codes','medium',false),
('p181','Secret codes','hard',false),
('p182','Secret codes','medium',false),
('p183','Secret codes','medium',false),
('p184','Secret codes','easy',false),
('p185','Secret codes','hard',false),
('p186','Secret codes','medium',false),
('p187','Secret codes','hard',false),
('p188','Secret codes','medium',false),
('p189','Secret codes','medium',false),
('p190','Secret codes','easy',false),
('p191','Secret codes','hard',false),
('p192','Secret codes','medium',false),
('p193','Secret codes','hard',false),
('p194','Secret codes','medium',false),
('p195','Secret codes','medium',false),
('p196','Secret codes','easy',false),
('p197','Secret codes','hard',false),
('p198','Secret codes','medium',false),
('p199','Secret codes','hard',false),
('p200','Secret codes','medium',false),
('p201','Secret codes','medium',false),
('p202','Secret codes','easy',false),
('p203','Secret codes','hard',false),
('p204','Secret codes','medium',false),
('p205','Secret codes','hard',false),
('p206','Secret codes','medium',false),
('p207','Secret codes','medium',false),
('p208','Secret codes','easy',false),
('p209','Secret codes','hard',false),
('p210','Secret codes','medium',false),
('p211','Secret codes','hard',false),
('p212','Secret codes','medium',false),
('p213','Secret codes','medium',false),
('p214','Secret codes','easy',false),
('p215','Secret codes','hard',false),
('p216','Secret codes','medium',false),
('p217','Secret codes','hard',false),
('p218','Secret codes','medium',false),
('p219','Secret codes','medium',false),
('p220','Secret codes','easy',false),
('p221','Number puzzles','easy',false),
('p222','Number puzzles','medium',false),
('p223','Number puzzles','hard',true),
('p224','Logic','medium',false),
('p225','Number puzzles','medium',false),
('p226','Logic','hard',true),
('p227','Number puzzles','easy',true),
('p228','Logic','hard',false),
('p229','Number puzzles','medium',false),
('p230','Number puzzles','hard',true),
('p231','Number puzzles','easy',true),
('p232','Number puzzles','medium',false),
('p233','Number puzzles','hard',false),
('p234','Logic','medium',true),
('p235','Number puzzles','medium',true),
('p236','Logic','hard',false),
('p237','Number puzzles','easy',false),
('p238','Logic','hard',true),
('p239','Number puzzles','medium',true),
('p240','Number puzzles','hard',false),
('p241','Number puzzles','easy',false),
('p242','Number puzzles','medium',true),
('p243','Number puzzles','hard',false),
('p244','Logic','medium',false),
('p245','Number puzzles','medium',true),
('p246','Logic','hard',true),
('p247','Number puzzles','easy',false),
('p248','Logic','hard',false),
('p249','Number puzzles','medium',true),
('p250','Number puzzles','hard',true),
('p251','Number puzzles','easy',false),
('p252','Number puzzles','medium',false),
('p253','Number puzzles','hard',true),
('p254','Logic','medium',true),
('p255','Number puzzles','medium',false),
('p256','Logic','hard',false),
('p257','Number puzzles','easy',true),
('p258','Logic','hard',true),
('p259','Number puzzles','medium',false),
('p260','Number puzzles','hard',false),
('p261','Number puzzles','easy',true),
('p262','Number puzzles','medium',true),
('p263','Number puzzles','hard',false),
('p264','Logic','medium',true),
('p265','Number puzzles','medium',true),
('p266','Logic','hard',false),
('p267','Number puzzles','easy',false),
('p268','Logic','hard',true),
('p269','Number puzzles','medium',true),
('p270','Number puzzles','hard',false),
('p271','Number puzzles','easy',false),
('p272','Number puzzles','medium',true),
('p273','Number puzzles','hard',true),
('p274','Logic','medium',false),
('p275','Number puzzles','medium',false),
('p276','Logic','hard',true),
('p277','Number puzzles','easy',true),
('p278','Logic','hard',false),
('p279','Number puzzles','medium',false),
('p280','Number puzzles','hard',true),
('p281','Number puzzles','easy',true),
('p282','Number puzzles','medium',false),
('p283','Number puzzles','hard',false),
('p284','Logic','medium',true),
('p285','Number puzzles','medium',false),
('p286','Logic','hard',false),
('p287','Number puzzles','easy',true),
('p288','Logic','hard',true),
('p289','Number puzzles','medium',false),
('p290','Number puzzles','hard',false),
('p291','Number puzzles','easy',true),
('p292','Number puzzles','medium',true),
('p293','Number puzzles','hard',false),
('p294','Logic','medium',false),
('p295','Number puzzles','medium',true),
('p296','Logic','hard',true),
('p297','Number puzzles','easy',false),
('p298','Logic','hard',false),
('p299','Number puzzles','medium',true),
('p300','Number puzzles','hard',true),
('p301','Number puzzles','easy',false),
('p302','Number puzzles','medium',false),
('p303','Number puzzles','hard',true),
('p304','Logic','medium',false),
('p305','Number puzzles','medium',false),
('p306','Logic','hard',true),
('p307','Number puzzles','easy',true),
('p308','Logic','hard',false),
('p309','Number puzzles','medium',false),
('p310','Number puzzles','hard',true),
('p311','Number puzzles','easy',true),
('p312','Number puzzles','medium',false),
('p313','Number puzzles','hard',false),
('p314','Logic','medium',true),
('p315','Number puzzles','medium',true),
('p316','Logic','hard',false),
('p317','Number puzzles','easy',false),
('p318','Logic','hard',true),
('p319','Number puzzles','medium',true),
('p320','Number puzzles','hard',false),
('p321','Number puzzles','easy',false),
('p322','Number puzzles','medium',true),
('p323','Number puzzles','hard',true),
('p324','Logic','medium',false),
('p325','Number puzzles','medium',true),
('p326','Logic','hard',true),
('p327','Number puzzles','easy',false),
('p328','Logic','hard',false),
('p329','Number puzzles','medium',true),
('p330','Number puzzles','hard',true),
('p331','Number puzzles','easy',false),
('p332','Number puzzles','medium',false),
('p333','Number puzzles','hard',true),
('p334','Logic','medium',true),
('p335','Number puzzles','medium',false),
('p336','Logic','hard',false),
('p337','Number puzzles','easy',true),
('p338','Logic','hard',true),
('p339','Number puzzles','medium',false),
('p340','Number puzzles','hard',false),
('p341','Number puzzles','easy',true),
('p342','Number puzzles','medium',true),
('p343','Number puzzles','hard',false),
('p344','Logic','medium',true),
('p345','Number puzzles','medium',true),
('p346','Logic','hard',false),
('p347','Number puzzles','easy',false),
('p348','Logic','hard',true),
('p349','Number puzzles','medium',true),
('p350','Number puzzles','hard',false),
('p351','Number puzzles','easy',false),
('p352','Number puzzles','medium',true),
('p353','Number puzzles','hard',true),
('p354','Logic','medium',false),
('p355','Number puzzles','medium',false),
('p356','Logic','hard',true),
('p357','Number puzzles','easy',true),
('p358','Logic','hard',false),
('p359','Number puzzles','medium',false),
('p360','Number puzzles','hard',true),
('p361','Number puzzles','easy',true),
('p362','Number puzzles','medium',false),
('p363','Number puzzles','hard',false),
('p364','Logic','medium',true),
('p365','Number puzzles','medium',false),
('p366','Logic','hard',false),
('p367','Number puzzles','easy',true),
('p368','Logic','hard',true),
('p369','Number puzzles','medium',false),
('p370','Number puzzles','hard',false),
('p371','Number puzzles','easy',true),
('p372','Number puzzles','medium',true),
('p373','Number puzzles','hard',false),
('p374','Logic','medium',false),
('p375','Number puzzles','medium',true),
('p376','Logic','hard',true),
('p377','Number puzzles','easy',false),
('p378','Logic','hard',false),
('p379','Number puzzles','medium',true),
('p380','Number puzzles','hard',true),
('p381','Number puzzles','easy',false),
('p382','Number puzzles','medium',false),
('p383','Number puzzles','hard',true),
('p384','Logic','medium',true),
('p385','Number puzzles','medium',false),
('p386','Logic','hard',true),
('p387','Number puzzles','easy',true),
('p388','Logic','hard',false),
('p389','Number puzzles','medium',false),
('p390','Number puzzles','hard',true),
('p391','Number puzzles','easy',true),
('p392','Number puzzles','medium',false),
('p393','Number puzzles','hard',false),
('p394','Logic','medium',true),
('p395','Number puzzles','medium',true),
('p396','Logic','hard',false),
('p397','Number puzzles','easy',false),
('p398','Logic','hard',true),
('p399','Number puzzles','medium',true),
('p400','Number puzzles','hard',false),
('p401','Number puzzles','easy',false),
('p402','Number puzzles','medium',true),
('p403','Number puzzles','hard',true),
('p404','Logic','medium',false),
('p405','Number puzzles','medium',true),
('p406','Logic','hard',true),
('p407','Number puzzles','easy',false),
('p408','Logic','hard',false),
('p409','Number puzzles','medium',true),
('p410','Number puzzles','hard',true),
('p411','Number puzzles','easy',false),
('p412','Number puzzles','medium',false),
('p413','Number puzzles','hard',true),
('p414','Logic','medium',true),
('p415','Number puzzles','medium',false),
('p416','Logic','hard',false),
('p417','Number puzzles','easy',true),
('p418','Logic','hard',true),
('p419','Number puzzles','medium',false),
('p420','Number puzzles','hard',false),
('p421','Number puzzles','easy',true),
('p422','Number puzzles','medium',true),
('p423','Number puzzles','hard',false),
('p424','Logic','medium',false),
('p425','Number puzzles','medium',true),
('p426','Logic','hard',false),
('p427','Number puzzles','easy',false),
('p428','Logic','hard',true),
('p429','Number puzzles','medium',true),
('p430','Number puzzles','hard',false),
('p431','Number puzzles','easy',false),
('p432','Number puzzles','medium',true),
('p433','Number puzzles','hard',true),
('p434','Logic','medium',false),
('p435','Number puzzles','medium',false),
('p436','Logic','hard',true),
('p437','Number puzzles','easy',true),
('p438','Logic','hard',false),
('p439','Number puzzles','medium',false),
('p440','Number puzzles','hard',true),
('p441','Number puzzles','easy',true),
('p442','Number puzzles','medium',false),
('p443','Number puzzles','hard',false),
('p444','Logic','medium',true),
('p445','Number puzzles','medium',true),
('p446','Logic','hard',false),
('p447','Number puzzles','easy',true),
('p448','Logic','hard',true),
('p449','Number puzzles','medium',false),
('p450','Number puzzles','hard',false),
('p451','Number puzzles','easy',true),
('p452','Number puzzles','medium',true),
('p453','Number puzzles','hard',false),
('p454','Logic','medium',false),
('p455','Number puzzles','medium',true),
('p456','Logic','hard',true),
('p457','Number puzzles','easy',false),
('p458','Logic','hard',false),
('p459','Number puzzles','medium',true),
('p460','Number puzzles','hard',true),
('p461','Number puzzles','easy',false),
('p462','Number puzzles','medium',false),
('p463','Number puzzles','hard',true),
('p464','Logic','medium',true),
('p465','Number puzzles','medium',false),
('p466','Logic','hard',true),
('p467','Number puzzles','easy',true),
('p468','Logic','hard',false),
('p469','Number puzzles','medium',false),
('p470','Number puzzles','hard',true),
('p471','Number puzzles','easy',true),
('p472','Number puzzles','medium',false),
('p473','Number puzzles','hard',false),
('p474','Logic','medium',true),
('p475','Number puzzles','medium',true),
('p476','Logic','hard',false),
('p477','Number puzzles','easy',false),
('p478','Logic','hard',true),
('p479','Number puzzles','medium',true),
('p480','Number puzzles','hard',false),
('p481','Number puzzles','easy',false),
('p482','Number puzzles','medium',true),
('p483','Number puzzles','hard',true),
('p484','Logic','medium',false),
('p485','Number puzzles','medium',false),
('p486','Logic','hard',true),
('p487','Number puzzles','easy',false),
('p488','Logic','hard',false),
('p489','Number puzzles','medium',true),
('p490','Number puzzles','hard',true),
('p491','Number puzzles','easy',false),
('p492','Number puzzles','medium',false),
('p493','Number puzzles','hard',true),
('p494','Logic','medium',true),
('p495','Number puzzles','medium',false),
('p496','Logic','hard',false),
('p497','Number puzzles','easy',true),
('p498','Logic','hard',true),
('p499','Number puzzles','medium',false),
('p500','Number puzzles','hard',false),
('p501','Number puzzles','easy',true),
('p502','Number puzzles','medium',true),
('p503','Number puzzles','hard',false),
('p504','Logic','medium',false),
('p505','Number puzzles','medium',true),
('p506','Logic','hard',true),
('p507','Number puzzles','easy',false),
('p508','Logic','hard',true),
('p509','Number puzzles','medium',true),
('p510','Number puzzles','hard',false),
('p511','Number puzzles','easy',false),
('p512','Number puzzles','medium',true),
('p513','Number puzzles','hard',true),
('p514','Logic','medium',false),
('p515','Number puzzles','medium',false),
('p516','Logic','hard',true),
('p517','Number puzzles','easy',true),
('p518','Logic','hard',false),
('p519','Number puzzles','medium',false),
('p520','Number puzzles','hard',true),
('p521','Number puzzles','easy',true),
('p522','Number puzzles','medium',false),
('p523','Number puzzles','hard',false),
('p524','Logic','medium',true),
('p525','Number puzzles','medium',true),
('p526','Logic','hard',false),
('p527','Number puzzles','easy',true),
('p528','Logic','hard',true),
('p529','Number puzzles','medium',false),
('p530','Number puzzles','hard',false),
('p531','Number puzzles','easy',true),
('p532','Number puzzles','medium',true),
('p533','Number puzzles','hard',false),
('p534','Logic','medium',false),
('p535','Number puzzles','medium',true),
('p536','Logic','hard',true),
('p537','Number puzzles','easy',false),
('p538','Logic','hard',false),
('p539','Number puzzles','medium',true),
('p540','Number puzzles','hard',true),
('p541','Number puzzles','easy',false),
('p542','Number puzzles','medium',false),
('p543','Number puzzles','hard',true),
('p544','Logic','medium',true),
('p545','Number puzzles','medium',false),
('p546','Logic','hard',false),
('p547','Number puzzles','easy',true),
('p548','Logic','hard',false),
('p549','Number puzzles','medium',false),
('p550','Number puzzles','hard',true),
('p551','Number puzzles','easy',true),
('p552','Number puzzles','medium',false),
('p553','Number puzzles','hard',false),
('p554','Logic','medium',true),
('p555','Number puzzles','medium',true),
('p556','Logic','hard',false),
('p557','Number puzzles','easy',false),
('p558','Logic','hard',true),
('p559','Number puzzles','medium',true),
('p560','Number puzzles','hard',false),
('p561','Number puzzles','easy',false),
('p562','Number puzzles','medium',true),
('p563','Number puzzles','hard',true),
('p564','Logic','medium',false),
('p565','Number puzzles','medium',false),
('p566','Logic','hard',true),
('p567','Number puzzles','easy',true),
('p568','Logic','hard',false),
('p569','Number puzzles','medium',true),
('p570','Number puzzles','hard',true),
('p571','Number puzzles','easy',false),
('p572','Number puzzles','medium',false),
('p573','Number puzzles','hard',true),
('p574','Logic','medium',true),
('p575','Number puzzles','medium',false),
('p576','Logic','hard',false),
('p577','Number puzzles','easy',true),
('p578','Logic','hard',true),
('p579','Number puzzles','medium',false),
('p580','Number puzzles','hard',false),
('p581','Number puzzles','easy',true),
('p582','Number puzzles','medium',true),
('p583','Number puzzles','hard',false),
('p584','Logic','medium',false),
('p585','Number puzzles','medium',true),
('p586','Logic','hard',true),
('p587','Number puzzles','easy',false),
('p588','Logic','hard',true),
('p589','Number puzzles','medium',true),
('p590','Number puzzles','hard',false),
('p591','Number puzzles','easy',false),
('p592','Number puzzles','medium',true),
('p593','Number puzzles','hard',true),
('p594','Logic','medium',false),
('p595','Number puzzles','medium',false),
('p596','Logic','hard',true),
('p597','Number puzzles','easy',true),
('p598','Logic','hard',false),
('p599','Number puzzles','medium',false),
('p600','Number puzzles','hard',true),
('p601','Number puzzles','easy',true),
('p602','Number puzzles','medium',false),
('p603','Number puzzles','hard',false),
('p604','Logic','medium',true),
('p605','Number puzzles','medium',true),
('p606','Logic','hard',false),
('p607','Number puzzles','easy',false),
('p608','Logic','hard',true),
('p609','Number puzzles','medium',false),
('p610','Number puzzles','hard',false),
('p611','Number puzzles','easy',true),
('p612','Number puzzles','medium',true),
('p613','Number puzzles','hard',false),
('p614','Logic','medium',false),
('p615','Number puzzles','medium',true),
('p616','Logic','hard',true),
('p617','Number puzzles','easy',false),
('p618','Logic','hard',false),
('p619','Number puzzles','medium',true),
('p620','Number puzzles','hard',true),
('p621','Christmas','easy',false),
('p622','Christmas','medium',false),
('p623','Christmas','hard',true),
('p624','Christmas','easy',true),
('p625','Christmas','medium',false),
('p626','Christmas','hard',false),
('p627','Christmas','easy',true),
('p628','Christmas','medium',false),
('p629','Christmas','hard',false),
('p630','Christmas','easy',true),
('p631','Christmas','medium',true),
('p632','Christmas','hard',false),
('p633','Christmas','easy',false),
('p634','Christmas','medium',true),
('p635','Christmas','hard',true),
('p636','Christmas','easy',false),
('p637','Christmas','medium',false),
('p638','Christmas','hard',true),
('p639','Christmas','easy',true),
('p640','Christmas','medium',false),
('p641','Christmas','hard',false),
('p642','Christmas','easy',true),
('p643','Christmas','medium',true),
('p644','Christmas','hard',false),
('p645','Christmas','easy',false),
('p646','Christmas','medium',true),
('p647','Christmas','hard',true),
('p648','Christmas','easy',false),
('p649','Christmas','medium',true),
('p650','Christmas','hard',true),
('p651','Christmas','easy',false),
('p652','Christmas','medium',false),
('p653','Christmas','hard',true),
('p654','Christmas','easy',true),
('p655','Christmas','medium',false),
('p656','Christmas','hard',false),
('p657','Christmas','easy',true),
('p658','Christmas','medium',true),
('p659','Christmas','hard',false),
('p660','Christmas','easy',false),
('p661','Christmas','medium',true),
('p662','Christmas','hard',true),
('p663','Christmas','easy',false),
('p664','Christmas','medium',false),
('p665','Christmas','hard',true),
('p666','Christmas','easy',true),
('p667','Christmas','medium',false),
('p668','Christmas','hard',false),
('p669','Christmas','easy',true),
('p670','Christmas','medium',false),
('p671','Christmas','hard',false),
('p672','Christmas','easy',true),
('p673','Christmas','medium',true),
('p674','Christmas','hard',false),
('p675','Christmas','easy',false),
('p676','Christmas','medium',true),
('p677','Christmas','hard',true),
('p678','Christmas','easy',false),
('p679','Christmas','medium',false),
('p680','Christmas','hard',true),
('p681','Christmas','easy',true),
('p682','Christmas','medium',false),
('p683','Christmas','hard',false),
('p684','Christmas','easy',true),
('p685','Christmas','medium',true),
('p686','Christmas','hard',false),
('p687','Christmas','easy',false),
('p688','Christmas','medium',true),
('p689','Christmas','hard',false),
('p690','Christmas','easy',false),
('p691','Christmas','medium',true),
('p692','Christmas','hard',true),
('p693','Christmas','easy',false),
('p694','Christmas','medium',false),
('p695','Christmas','hard',true),
('p696','Christmas','easy',true),
('p697','Christmas','medium',false),
('p698','Christmas','hard',false),
('p699','Christmas','easy',true),
('p700','Christmas','medium',true),
('p701','Christmas','hard',false),
('p702','Christmas','easy',false),
('p703','Christmas','medium',true),
('p704','Christmas','hard',true),
('p705','Christmas','easy',false),
('p706','Christmas','medium',false),
('p707','Christmas','hard',true),
('p708','Christmas','easy',true),
('p709','Christmas','medium',false),
('p710','Christmas','hard',true),
('Sport-0','Sport','easy',true),
('Sport-1','Sport','easy',true),
('Sport-2','Sport','easy',false),
('Sport-3','Sport','easy',false),
('Sport-4','Sport','easy',true),
('Sport-5','Sport','easy',false),
('Sport-6','Sport','medium',true),
('Sport-7','Sport','medium',false),
('Sport-8','Sport','medium',true),
('Sport-9','Sport','medium',false),
('Sport-10','Sport','medium',false),
('Sport-11','Sport','medium',true),
('Sport-12','Sport','hard',true),
('Sport-13','Sport','hard',false),
('Sport-14','Sport','hard',false),
('Sport-15','Sport','hard',true),
('Sport-16','Sport','hard',true),
('Sport-17','Sport','hard',false),
('Sport-18','Sport','easy',true),
('Sport-19','Sport','easy',true),
('Sport-20','Sport','medium',true),
('Sport-21','Sport','medium',true),
('Sport-22','Sport','medium',true),
('Sport-23','Sport','hard',true),
('Sport-24','Sport','hard',true),
('Sport-25','Sport','medium',true),
('Sport-26','Sport','easy',true),
('Sport-27','Sport','hard',true),
('Geography-0','Geography','easy',true),
('Geography-1','Geography','easy',false),
('Geography-2','Geography','easy',true),
('Geography-3','Geography','easy',false),
('Geography-4','Geography','easy',true),
('Geography-5','Geography','easy',false),
('Geography-6','Geography','medium',true),
('Geography-7','Geography','medium',false),
('Geography-8','Geography','medium',true),
('Geography-9','Geography','medium',false),
('Geography-10','Geography','medium',true),
('Geography-11','Geography','medium',false),
('Geography-12','Geography','hard',true),
('Geography-13','Geography','hard',false),
('Geography-14','Geography','hard',true),
('Geography-15','Geography','hard',false),
('Geography-16','Geography','hard',true),
('Geography-17','Geography','hard',false),
('Geography-18','Geography','easy',true),
('Geography-19','Geography','easy',true),
('Geography-20','Geography','easy',true),
('Geography-21','Geography','medium',true),
('Geography-22','Geography','medium',true),
('Geography-23','Geography','medium',true),
('Geography-24','Geography','hard',true),
('Geography-26','Geography','medium',true),
('Geography-27','Geography','easy',true),
('Geography-28','Geography','medium',true),
('Geography-29','Geography','hard',true),
('Music-0','Music','easy',true),
('Music-1','Music','easy',false),
('Music-2','Music','easy',true),
('Music-3','Music','easy',false),
('Music-4','Music','easy',true),
('Music-5','Music','easy',false),
('Music-6','Music','medium',true),
('Music-7','Music','medium',false),
('Music-8','Music','medium',true),
('Music-9','Music','medium',false),
('Music-10','Music','medium',true),
('Music-11','Music','medium',false),
('Music-12','Music','hard',true),
('Music-13','Music','hard',false),
('Music-14','Music','hard',true),
('Music-15','Music','hard',false),
('Music-16','Music','hard',true),
('Music-17','Music','hard',false),
('Music-18','Music','easy',true),
('Music-20','Music','medium',true),
('Music-21','Music','medium',true),
('Music-22','Music','medium',true),
('Music-24','Music','hard',true),
('Music-25','Music','medium',true),
('Music-26','Music','easy',true),
('Music-27','Music','hard',true),
('Film-0','Film','easy',true),
('Film-1','Film','easy',false),
('Film-2','Film','easy',true),
('Film-3','Film','easy',false),
('Film-4','Film','easy',false),
('Film-5','Film','easy',true),
('Film-6','Film','medium',true),
('Film-7','Film','medium',false),
('Film-8','Film','medium',true),
('Film-9','Film','medium',false),
('Film-10','Film','medium',true),
('Film-11','Film','medium',false),
('Film-12','Film','hard',true),
('Film-13','Film','hard',false),
('Film-14','Film','hard',true),
('Film-15','Film','hard',false),
('Film-16','Film','hard',true),
('Film-17','Film','hard',false),
('Film-18','Film','easy',true),
('Film-19','Film','easy',true),
('Film-20','Film','medium',true),
('Film-21','Film','medium',true),
('Film-22','Film','medium',true),
('Film-23','Film','hard',true),
('Film-24','Film','hard',true),
('Film-25','Film','medium',true),
('Film-26','Film','easy',true),
('Film-27','Film','hard',true),
('General knowledge-0','General knowledge','easy',true),
('General knowledge-1','General knowledge','easy',true),
('General knowledge-2','General knowledge','easy',true),
('General knowledge-3','General knowledge','medium',true),
('General knowledge-4','General knowledge','medium',true),
('General knowledge-5','General knowledge','easy',true),
('General knowledge-6','General knowledge','medium',true),
('General knowledge-7','General knowledge','hard',true),
('General knowledge-8','General knowledge','medium',true),
('General knowledge-9','General knowledge','medium',true),
('General knowledge-10','General knowledge','easy',true),
('General knowledge-11','General knowledge','hard',true),
('Science-0','Science','easy',true),
('Science-1','Science','easy',true),
('Science-2','Science','easy',true),
('Science-3','Science','medium',true),
('Science-4','Science','medium',true),
('Science-5','Science','medium',true),
('Science-6','Science','hard',true),
('Science-7','Science','hard',true),
('Science-8','Science','medium',true),
('Science-10','Science','medium',true),
('Science-11','Science','hard',true),
('Nature-0','Nature','easy',true),
('Nature-1','Nature','easy',true),
('Nature-3','Nature','medium',true),
('Nature-4','Nature','medium',true),
('Nature-5','Nature','medium',true),
('Nature-6','Nature','hard',true),
('Nature-7','Nature','hard',true),
('Nature-8','Nature','medium',true),
('Nature-9','Nature','easy',true),
('Nature-10','Nature','medium',true),
('Nature-11','Nature','hard',true),
('Food & drink-0','Food & drink','easy',true),
('Food & drink-1','Food & drink','easy',true),
('Food & drink-2','Food & drink','easy',true),
('Food & drink-3','Food & drink','medium',true),
('Food & drink-4','Food & drink','medium',true),
('Food & drink-5','Food & drink','medium',true),
('Food & drink-6','Food & drink','hard',true),
('Food & drink-7','Food & drink','hard',true),
('Food & drink-8','Food & drink','medium',true),
('Food & drink-9','Food & drink','easy',true),
('Food & drink-10','Food & drink','medium',true),
('Food & drink-11','Food & drink','hard',true),
('History-0','History','easy',true),
('History-1','History','easy',true),
('History-2','History','medium',true),
('History-3','History','medium',true),
('History-4','History','medium',true),
('History-5','History','hard',true),
('History-6','History','hard',true),
('History-7','History','medium',true),
('History-8','History','easy',true),
('History-9','History','medium',true),
('History-10','History','hard',true),
('History-11','History','medium',true);
insert into public.family_speed_questions(id,category,level,prompt,options,answer) values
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
('Geography-18','Geography','easy','Which country has the city of Barcelona?','["Spain","Italy","France","Portugal"]'::jsonb,'Spain'),
('Geography-19','Geography','easy','Which ocean separates Britain and North America?','["Atlantic","Pacific","Indian","Arctic"]'::jsonb,'Atlantic'),
('Geography-20','Geography','easy','Which country has a maple leaf on its national flag?','["Canada","Australia","Mexico","Brazil"]'::jsonb,'Canada'),
('Geography-21','Geography','medium','What is the capital of Norway?','["Oslo","Stockholm","Helsinki","Copenhagen"]'::jsonb,'Oslo'),
('Geography-22','Geography','medium','Which country is home to the city of Marrakech?','["Morocco","Egypt","Tunisia","Algeria"]'::jsonb,'Morocco'),
('Geography-23','Geography','medium','In which country would you find the city of Salzburg?','["Austria","Germany","Switzerland","Belgium"]'::jsonb,'Austria'),
('Geography-24','Geography','hard','Which European country has the capital Ljubljana?','["Slovenia","Slovakia","Croatia","Hungary"]'::jsonb,'Slovenia'),
('Geography-26','Geography','medium','Which river flows through Budapest?','["Danube","Rhine","Seine","Thames"]'::jsonb,'Danube'),
('Geography-27','Geography','easy','Which continent contains the Sahara Desert?','["Africa","Asia","Europe","Australia"]'::jsonb,'Africa'),
('Geography-28','Geography','medium','Which country contains the island of Sicily?','["Italy","Greece","Malta","Spain"]'::jsonb,'Italy'),
('Geography-29','Geography','hard','Which country has the city of Porto?','["Portugal","Brazil","Spain","Argentina"]'::jsonb,'Portugal'),
('Music-18','Music','easy','Which instrument has black and white keys?','["Piano","Trumpet","Violin","Drums"]'::jsonb,'Piano'),
('Music-20','Music','medium','Who sang the original recording of Rocket Man released in 1972?','["Elton John","David Bowie","Rod Stewart","Billy Joel"]'::jsonb,'Elton John'),
('Music-21','Music','medium','Which musical instrument has pipes and is often found in churches?','["Organ","Violin","Cello","Harp"]'::jsonb,'Organ'),
('Music-22','Music','medium','Which composer wrote The Four Seasons?','["Vivaldi","Mozart","Beethoven","Bach"]'::jsonb,'Vivaldi'),
('Music-24','Music','hard','Which classical composer wrote the opera The Magic Flute?','["Mozart","Verdi","Puccini","Wagner"]'::jsonb,'Mozart'),
('Music-25','Music','medium','Which British band released the album A Night at the Opera in 1975?','["Queen","Genesis","Pink Floyd","Fleetwood Mac"]'::jsonb,'Queen'),
('Music-26','Music','easy','What is a person who leads an orchestra called?','["Conductor","Soloist","Producer","Composer"]'::jsonb,'Conductor'),
('Music-27','Music','hard','How many strings does a standard classical guitar have?','["6","4","5","8"]'::jsonb,'6'),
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
('Science-0','Science','easy','Which planet is closest to the Sun?','["Mercury","Mars","Venus","Earth"]'::jsonb,'Mercury'),
('Science-1','Science','easy','What gas do humans breathe in that their bodies need to survive?','["Oxygen","Helium","Hydrogen","Neon"]'::jsonb,'Oxygen'),
('Science-2','Science','easy','What force pulls objects towards the Earth?','["Gravity","Magnetism","Friction","Electricity"]'::jsonb,'Gravity'),
('Science-3','Science','medium','What is the chemical symbol for sodium?','["Na","So","S","N"]'::jsonb,'Na'),
('Science-4','Science','medium','Which organ pumps blood around the body?','["Heart","Liver","Lung","Kidney"]'::jsonb,'Heart'),
('Science-5','Science','medium','How many bones are in a typical adult human skeleton?','["206","196","216","186"]'::jsonb,'206'),
('Science-6','Science','hard','What is the SI unit of electric current?','["Ampere","Volt","Watt","Ohm"]'::jsonb,'Ampere'),
('Science-7','Science','hard','What is the largest moon of Saturn?','["Titan","Europa","Io","Triton"]'::jsonb,'Titan'),
('Science-8','Science','medium','Which planet has the Great Red Spot?','["Jupiter","Saturn","Neptune","Mars"]'::jsonb,'Jupiter'),
('Science-10','Science','medium','What is the process by which plants make sugars using light?','["Photosynthesis","Respiration","Evaporation","Fermentation"]'::jsonb,'Photosynthesis'),
('Science-11','Science','hard','What is the chemical symbol for potassium?','["K","P","Po","Pt"]'::jsonb,'K'),
('Nature-0','Nature','easy','Which animal is known for its black and white stripes?','["Zebra","Giraffe","Leopard","Kangaroo"]'::jsonb,'Zebra'),
('Nature-1','Nature','easy','What is a young frog called?','["Tadpole","Calf","Cub","Chick"]'::jsonb,'Tadpole'),
('Nature-3','Nature','medium','What is the largest living land animal?','["African elephant","Hippopotamus","White rhinoceros","Giraffe"]'::jsonb,'African elephant'),
('Nature-4','Nature','medium','Which bird is famous for its ability to hover and fly backwards?','["Hummingbird","Sparrow","Owl","Pigeon"]'::jsonb,'Hummingbird'),
('Nature-5','Nature','medium','What is the name for animals that eat only plants?','["Herbivores","Carnivores","Omnivores","Insectivores"]'::jsonb,'Herbivores'),
('Nature-6','Nature','hard','Which mammal lays eggs?','["Platypus","Koala","Wombat","Sloth"]'::jsonb,'Platypus'),
('Nature-7','Nature','hard','What type of animal is an axolotl?','["Salamander","Fish","Lizard","Turtle"]'::jsonb,'Salamander'),
('Nature-8','Nature','medium','What kind of animal is a narwhal?','["Whale","Shark","Seal","Octopus"]'::jsonb,'Whale'),
('Nature-9','Nature','easy','Which farm animal is typically shorn for wool?','["Sheep","Cow","Pig","Horse"]'::jsonb,'Sheep'),
('Nature-10','Nature','medium','What is the main food of a giant panda?','["Bamboo","Eucalyptus","Grass","Acorns"]'::jsonb,'Bamboo'),
('Nature-11','Nature','hard','What is the name of the pigment that gives leaves their green colour?','["Chlorophyll","Melanin","Carotene","Haemoglobin"]'::jsonb,'Chlorophyll'),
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
('History-11','History','medium','Which ancient people built Hadrian''s Wall?','["Romans","Vikings","Saxons","Greeks"]'::jsonb,'Romans') on conflict(id) do nothing;
create function public.family_question_counts(hashes text[],cat text,diff text,choice_only boolean) returns jsonb
language plpgsql security invoker set search_path='' as $$
declare result jsonb; ph text;
begin
 if cat is null or diff not in ('mixed','easy','medium','hard') then raise exception 'Invalid question filter';end if;
 -- Reset a player's eligible pool only when all of that pool has been seen.
 foreach ph in array hashes loop
  if exists(select 1 from public.family_question_catalog q where (cat='Mixed' or q.category=cat) and (diff='mixed' or q.level=diff) and (not choice_only or q.choice))
  and not exists(select 1 from public.family_question_catalog q where (cat='Mixed' or q.category=cat) and (diff='mixed' or q.level=diff) and (not choice_only or q.choice) and not exists(select 1 from public.family_question_seen z where z.profile_hash=ph and z.question_id=q.id)) then
   delete from public.family_question_seen z using public.family_question_catalog q where z.profile_hash=ph and z.question_id=q.id and (cat='Mixed' or q.category=cat) and (diff='mixed' or q.level=diff) and (not choice_only or q.choice);
  end if;
 end loop;
 select coalesce(jsonb_object_agg(question_id,n),'{}') into result from (select z.question_id,count(*) n from public.family_question_seen z join public.family_question_catalog q on q.id=z.question_id where z.profile_hash=any(hashes) and (cat='Mixed' or q.category=cat) and (diff='mixed' or q.level=diff) and (not choice_only or q.choice) group by z.question_id) x;
 return result;
end;$$;
revoke execute on function public.family_question_counts(text[],text,text,boolean) from public,anon,authenticated;
grant execute on function public.family_question_counts(text[],text,text,boolean) to service_role;
create function public.family_speed_deck(settings text,hashes text[]) returns jsonb
language plpgsql security invoker set search_path='' as $$
declare cfg jsonb:=settings::jsonb; n int; duration int; deck jsonb; counts jsonb;
begin
 n:=(cfg->>'length')::int;duration:=(cfg->>'seconds')::int;
 if n is null or n not between 2 and 20 or duration is null or duration not in (5,10,15,20,30,45,60) or coalesce(cfg->>'variant','') not in ('fast','buzzer') or coalesce(cfg->>'difficulty','') not in ('mixed','easy','medium','hard') or coalesce(cfg->>'category','')='' then raise exception 'Invalid speed quiz settings'; end if;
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
 ans jsonb; correct boolean; place_no int; choice text; delta_seconds int; scoreold jsonb; options_json jsonb; speed_changed boolean:=false; sp_public jsonb;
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
 -- Finalise timed questions and expired buzzer turns before processing the next request.
 if k='speed' and s.speed is not null and s.speed->>'phase'='open' then
  sp:=s.speed;ans:=sp->'answers';deadline:=(sp->>'deadline')::timestamptz;turnside:=sp->>'turn';
  if turnside is not null and (sp->>'turn_until')::timestamptz<=moment then
   ans:=jsonb_set(ans,array[turnside],jsonb_build_object('correct',false,'points',0,'timeout',true));
   sp:=sp||jsonb_build_object('answers',ans,'turn',null,'turn_until',null);speed_changed:=true;
  end if;
  if moment>=deadline or (select count(*) from jsonb_each(ans))=cardinality(s.names) then
   for i in 1..cardinality(s.names) loop
    if not ans ? i::text then ans:=jsonb_set(ans,array[i::text],jsonb_build_object('correct',false,'points',0,'timeout',true));end if;
   end loop;
   sp:=sp||jsonb_build_object('answers',ans,'phase',case when (sp->>'idx')::int+1=jsonb_array_length(sp->'deck') then 'finished' else 'closed' end,'turn',null,'turn_until',null);speed_changed:=true;
   if sp->>'phase'='finished' then
    for i in 1..cardinality(s.names) loop
     scorekey:=s.round_no::text||':'||i::text;scoreold:=coalesce(s.scores->scorekey,jsonb_build_object('side',i,'round',s.round_no,'points',0,'seconds',0));
     s.scores:=jsonb_set(s.scores,array[scorekey],scoreold||'{"done":true}'::jsonb);
     insert into public.family_history(profile_hash,code,generation,round_no,kind,player_name,points,seconds)
     values(s.players->i::text->>'hash',c,s.generation,s.round_no,k,s.names[i],(scoreold->>'points')::int,(scoreold->>'seconds')::int) on conflict do nothing;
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
  s.speed:=sp||jsonb_build_object('idx',i,'phase','open','opened',opened,'deadline',deadline,'options',options_json,'answers','{}'::jsonb,'turn',null,'turn_until',null);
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
  sp:=s.speed;sp_public:=sp-'deck'-'answers';sp_public:=sp_public||jsonb_build_object('total',jsonb_array_length(sp->'deck'),'responded',(select coalesce(jsonb_agg(key),'[]') from jsonb_each(sp->'answers')),'mine',sp->'answers'->side,'server_now',clock_timestamp());
  if sp->>'phase'='open' and clock_timestamp()<(sp->>'opened')::timestamptz then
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
