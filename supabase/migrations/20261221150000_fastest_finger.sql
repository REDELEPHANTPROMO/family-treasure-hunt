alter table public.family_sessions drop constraint family_sessions_kind_check;
alter table public.family_sessions add constraint family_sessions_kind_check check(kind in ('hunt','quiz','speed'));
alter table public.family_history drop constraint family_history_kind_check;
alter table public.family_history add constraint family_history_kind_check check(kind in ('hunt','quiz','speed'));
alter table public.family_sessions add column speed jsonb;
create table public.family_speed_questions(id text primary key, category text not null, level text not null, prompt text not null, options jsonb not null, answer text not null);
alter table public.family_speed_questions enable row level security;
revoke all on public.family_speed_questions from public,anon,authenticated;
grant select on public.family_speed_questions to service_role;
insert into public.family_speed_questions(id,category,level,prompt,options,answer) values
('p6','Riddles & puzzles','easy','Which number comes next: 2, 4, 8, 16, ?','["32", "35", "38", "29"]'::jsonb,'32'),
('p13','Riddles & puzzles','medium','Find the hidden number: 4, 9, 16, 25, 36, ?','["49", "54", "59", "44"]'::jsonb,'49'),
('p17','Riddles & puzzles','medium','I am a three-digit number. My tens digit is five. My hundreds digit is twice my units digit. My digits add to eleven. What number am I?','["452", "497", "542", "407"]'::jsonb,'452'),
('p20','Riddles & puzzles','hard','A gift costs £110 including a decoration. The gift costs £100 more than the decoration. How much does the decoration cost in pounds?','["5", "6", "7", "4"]'::jsonb,'5'),
('p25','Riddles & puzzles','hard','How many times does the digit 9 appear in the whole numbers 1 through 100?','["20", "22", "24", "18"]'::jsonb,'20'),
('p28','Riddles & puzzles','hard','A number multiplied by itself is 81. What is the positive number?','["9", "10", "11", "8"]'::jsonb,'9'),
('p33','Riddles & puzzles','medium','What number is half of a quarter of 80?','["10", "11", "12", "9"]'::jsonb,'10'),
('p36','Riddles & puzzles','medium','What is the Roman numeral XL in ordinary numbers?','["40", "44", "48", "36"]'::jsonb,'40'),
('p37','Riddles & puzzles','hard','If five machines make five items in five minutes, how many minutes do 100 machines take to make 100 items?','["5", "6", "7", "4"]'::jsonb,'5'),
('p41','Christmas','easy','What is the name of the reindeer with the shiny red nose?','["rudolph", "Dasher", "Comet", "Blitzen"]'::jsonb,'rudolph'),
('p42','Christmas','easy','Which plant do people traditionally kiss underneath at Christmas?','["mistletoe", "Holly", "Ivy", "Fir"]'::jsonb,'mistletoe'),
('p44','Christmas','easy','What day comes immediately after Christmas Day in Britain?','["boxing day", "Christmas Eve", "New Year’s Day", "Twelfth Night"]'::jsonb,'boxing day'),
('p48','Christmas','easy','What bird is traditionally served as the main course at many British Christmas dinners?','["turkey", "Duck", "Goose", "Chicken"]'::jsonb,'turkey'),
('p54','Christmas','easy','What is the snowman called in the animated Disney film Frozen?','["olaf", "Sven", "Kristoff", "Hans"]'::jsonb,'olaf'),
('p55','Christmas','medium','What is the first name of Scrooge in A Christmas Carol?','["ebenezer", "Jacob", "Oliver", "Arthur"]'::jsonb,'ebenezer'),
('p56','Christmas','medium','Which author wrote A Christmas Carol?','["charles dickens", "Jane Austen", "Thomas Hardy", "Robert Louis Stevenson"]'::jsonb,'charles dickens'),
('p59','Christmas','medium','What is the name of the boy accidentally left behind in Home Alone?','["kevin", "Harry", "Buzz", "Peter"]'::jsonb,'kevin'),
('p60','Christmas','medium','Which composer wrote the music for The Nutcracker ballet?','["tchaikovsky", "Mozart", "Bach", "Beethoven"]'::jsonb,'tchaikovsky'),
('p63','Christmas','medium','Which country is credited with the modern Christmas tree tradition?','["germany", "France", "Italy", "Norway"]'::jsonb,'germany'),
('p71','Christmas','hard','If you open one calendar door daily from 1 December to 24 December, how many doors have you opened by the end of 18 December?','["18", "20", "22", "16"]'::jsonb,'18'),
('p75','Christmas','hard','Which language gives us the festive greeting Feliz Navidad?','["spanish", "Italian", "Portuguese", "French"]'::jsonb,'spanish'),
('p77','Christmas','hard','Which evergreen tree gives its name to a Christmas carol whose German title is O Tannenbaum?','["fir", "Oak", "Birch", "Beech"]'::jsonb,'fir'),
('p87','Christmas','easy','What animal pulls Santa’s sleigh in the usual Christmas story?','["reindeer", "Horses", "Elk", "Donkeys"]'::jsonb,'reindeer'),
('p89','Christmas','medium','How many days elapse from 25 December to 1 January?','["7", "8", "9", "6"]'::jsonb,'7'),
('p91','General knowledge','easy','What is the capital of France?','["paris", "Madrid", "Rome", "Berlin"]'::jsonb,'paris'),
('p93','General knowledge','easy','What planet is known as the Red Planet?','["mars", "Venus", "Jupiter", "Mercury"]'::jsonb,'mars'),
('p94','General knowledge','easy','What is the largest ocean on Earth?','["pacific", "Atlantic", "Indian", "Arctic"]'::jsonb,'pacific'),
('p101','General knowledge','medium','Which planet is the largest in our solar system?','["jupiter", "Saturn", "Neptune", "Earth"]'::jsonb,'jupiter'),
('p104','General knowledge','medium','What is the capital of Canada?','["ottawa", "Toronto", "Vancouver", "Montreal"]'::jsonb,'ottawa'),
('p106','General knowledge','medium','What is the name of the longest river entirely in the UK?','["severn", "Thames", "Trent", "Clyde"]'::jsonb,'severn'),
('p112','General knowledge','hard','Which chemical element has the symbol Fe?','["iron", "Lead", "Tin", "Copper"]'::jsonb,'iron'),
('p113','General knowledge','hard','What is the name of the process by which plants use light to produce sugars?','["photosynthesis", "Respiration", "Fermentation", "Germination"]'::jsonb,'photosynthesis'),
('p115','General knowledge','hard','What is the capital of Iceland?','["reykjavik", "Oslo", "Helsinki", "Stockholm"]'::jsonb,'reykjavik'),
('p116','General knowledge','hard','Which number is the only even prime number?','["2", "3", "4", "1"]'::jsonb,'2'),
('p120','General knowledge','hard','Which of the Earth’s layers sits directly beneath its crust?','["mantle", "Inner core", "Outer core", "Atmosphere"]'::jsonb,'mantle'),
('p223','Number puzzles','hard','A £60 item is discounted by 10%. What is the sale price in pounds?','["54", "59", "64", "49"]'::jsonb,'54'),
('p226','Logic','hard','Three consecutive whole numbers add up to 24. What is the largest?','["9", "10", "11", "8"]'::jsonb,'9'),
('p227','Number puzzles','easy','You have 12 sweets. You give 3 away. How many remain?','["9", "10", "11", "8"]'::jsonb,'9'),
('p230','Number puzzles','hard','What is 9 squared minus 8 squared?','["17", "19", "21", "15"]'::jsonb,'17'),
('p231','Number puzzles','easy','A family has 4 gifts and buys 4 more. How many gifts do they now have?','["8", "9", "10", "7"]'::jsonb,'8'),
('p234','Logic','medium','Complete the sequence: 4, 8, 12, 16, ?','["20", "22", "24", "18"]'::jsonb,'20'),
('p235','Number puzzles','medium','A journey begins at 09:07 and ends at 09:35. How many minutes does it take?','["28", "31", "34", "25"]'::jsonb,'28'),
('p238','Logic','hard','Find the next number: 4, 7, 12, 19, ?','["28", "31", "34", "25"]'::jsonb,'28'),
('p239','Number puzzles','medium','You need 4 identical items at £6 each. You pay with £35. How much change do you receive? Enter pounds.','["11", "12", "13", "10"]'::jsonb,'11'),
('p242','Number puzzles','medium','A box contains 5 packets with 5 chocolates each. How many chocolates are in the box?','["25", "28", "31", "22"]'::jsonb,'25'),
('p245','Number puzzles','medium','A journey begins at 09:14 and ends at 09:45. How many minutes does it take?','["31", "34", "37", "28"]'::jsonb,'31'),
('p246','Logic','hard','Three consecutive whole numbers add up to 30. What is the largest?','["11", "12", "13", "10"]'::jsonb,'11'),
('p249','Number puzzles','medium','You need 5 identical items at £7 each. You pay with £47. How much change do you receive? Enter pounds.','["12", "13", "14", "11"]'::jsonb,'12'),
('p250','Number puzzles','hard','What is 11 squared minus 10 squared?','["21", "23", "25", "19"]'::jsonb,'21'),
('p253','Number puzzles','hard','A £120 item is discounted by 25%. What is the sale price in pounds?','["90", "99", "108", "81"]'::jsonb,'90'),
('p254','Logic','medium','Complete the sequence: 6, 12, 18, 24, ?','["30", "33", "36", "27"]'::jsonb,'30'),
('p257','Number puzzles','easy','You have 24 sweets. You give 6 away. How many remain?','["18", "20", "22", "16"]'::jsonb,'18'),
('p258','Logic','hard','Find the next number: 6, 11, 18, 27, ?','["38", "42", "46", "34"]'::jsonb,'38'),
('p261','Number puzzles','easy','A family has 7 gifts and buys 7 more. How many gifts do they now have?','["14", "15", "16", "13"]'::jsonb,'14'),
('p262','Number puzzles','medium','A box contains 7 packets with 7 chocolates each. How many chocolates are in the box?','["49", "54", "59", "44"]'::jsonb,'49'),
('p264','Logic','medium','Complete the sequence: 7, 14, 21, 28, ?','["35", "39", "43", "31"]'::jsonb,'35'),
('p265','Number puzzles','medium','A journey begins at 09:28 and ends at 10:05. How many minutes does it take?','["37", "41", "45", "33"]'::jsonb,'37'),
('p268','Logic','hard','Find the next number: 7, 13, 21, 31, ?','["43", "47", "51", "39"]'::jsonb,'43'),
('p269','Number puzzles','medium','You need 7 identical items at £9 each. You pay with £77. How much change do you receive? Enter pounds.','["14", "15", "16", "13"]'::jsonb,'14'),
('p272','Number puzzles','medium','A box contains 8 packets with 8 chocolates each. How many chocolates are in the box?','["64", "70", "76", "58"]'::jsonb,'64'),
('p273','Number puzzles','hard','A £160 item is discounted by 35%. What is the sale price in pounds?','["104", "114", "124", "94"]'::jsonb,'104'),
('p276','Logic','hard','Three consecutive whole numbers add up to 39. What is the largest?','["14", "15", "16", "13"]'::jsonb,'14'),
('p277','Number puzzles','easy','You have 32 sweets. You give 8 away. How many remain?','["24", "26", "28", "22"]'::jsonb,'24'),
('p280','Number puzzles','hard','What is 14 squared minus 13 squared?','["27", "30", "33", "24"]'::jsonb,'27'),
('p281','Number puzzles','easy','A family has 9 gifts and buys 9 more. How many gifts do they now have?','["18", "20", "22", "16"]'::jsonb,'18'),
('p284','Logic','medium','Complete the sequence: 9, 18, 27, 36, ?','["45", "50", "55", "40"]'::jsonb,'45'),
('p287','Number puzzles','easy','You have 36 sweets. You give 9 away. How many remain?','["27", "30", "33", "24"]'::jsonb,'27'),
('p288','Logic','hard','Find the next number: 9, 17, 27, 39, ?','["53", "58", "63", "48"]'::jsonb,'53'),
('p291','Number puzzles','easy','A family has 10 gifts and buys 10 more. How many gifts do they now have?','["20", "22", "24", "18"]'::jsonb,'20'),
('p292','Number puzzles','medium','A box contains 10 packets with 10 chocolates each. How many chocolates are in the box?','["100", "110", "120", "90"]'::jsonb,'100'),
('p295','Number puzzles','medium','A journey begins at 09:49 and ends at 10:35. How many minutes does it take?','["46", "51", "56", "41"]'::jsonb,'46'),
('p296','Logic','hard','Three consecutive whole numbers add up to 45. What is the largest?','["16", "18", "20", "14"]'::jsonb,'16'),
('p299','Number puzzles','medium','You need 5 identical items at £5 each. You pay with £42. How much change do you receive? Enter pounds.','["17", "19", "21", "15"]'::jsonb,'17'),
('p300','Number puzzles','hard','What is 16 squared minus 15 squared?','["31", "34", "37", "28"]'::jsonb,'31'),
('p303','Number puzzles','hard','A £220 item is discounted by 50%. What is the sale price in pounds?','["110", "121", "132", "99"]'::jsonb,'110'),
('p306','Logic','hard','Three consecutive whole numbers add up to 48. What is the largest?','["17", "19", "21", "15"]'::jsonb,'17'),
('p307','Number puzzles','easy','You have 36 sweets. You give 3 away. How many remain?','["33", "36", "39", "30"]'::jsonb,'33'),
('p310','Number puzzles','hard','What is 17 squared minus 16 squared?','["33", "36", "39", "30"]'::jsonb,'33'),
('p311','Number puzzles','easy','A family has 12 gifts and buys 4 more. How many gifts do they now have?','["16", "18", "20", "14"]'::jsonb,'16'),
('p314','Logic','medium','Complete the sequence: 12, 16, 20, 24, ?','["28", "31", "34", "25"]'::jsonb,'28'),
('p315','Number puzzles','medium','A journey begins at 10:03 and ends at 10:55. How many minutes does it take?','["52", "57", "62", "47"]'::jsonb,'52'),
('p318','Logic','hard','Find the next number: 12, 14, 18, 24, ?','["32", "35", "38", "29"]'::jsonb,'32'),
('p319','Number puzzles','medium','You need 7 identical items at £7 each. You pay with £68. How much change do you receive? Enter pounds.','["19", "21", "23", "17"]'::jsonb,'19'),
('p322','Number puzzles','medium','A box contains 13 packets with 5 chocolates each. How many chocolates are in the box?','["65", "72", "79", "58"]'::jsonb,'65'),
('p323','Number puzzles','hard','A £260 item is discounted by 15%. What is the sale price in pounds?','["221", "243", "265", "199"]'::jsonb,'221'),
('p325','Number puzzles','medium','A journey begins at 10:10 and ends at 11:05. How many minutes does it take?','["55", "61", "67", "49"]'::jsonb,'55'),
('p326','Logic','hard','Three consecutive whole numbers add up to 54. What is the largest?','["19", "21", "23", "17"]'::jsonb,'19'),
('p329','Number puzzles','medium','You need 3 identical items at £8 each. You pay with £44. How much change do you receive? Enter pounds.','["20", "22", "24", "18"]'::jsonb,'20'),
('p330','Number puzzles','hard','What is 19 squared minus 18 squared?','["37", "41", "45", "33"]'::jsonb,'37'),
('p333','Number puzzles','hard','A £280 item is discounted by 20%. What is the sale price in pounds?','["224", "246", "268", "202"]'::jsonb,'224'),
('p334','Logic','medium','Complete the sequence: 14, 20, 26, 32, ?','["38", "42", "46", "34"]'::jsonb,'38'),
('p337','Number puzzles','easy','You have 48 sweets. You give 6 away. How many remain?','["42", "46", "50", "38"]'::jsonb,'42'),
('p338','Logic','hard','Find the next number: 14, 18, 24, 32, ?','["42", "46", "50", "38"]'::jsonb,'42'),
('p341','Number puzzles','easy','A family has 15 gifts and buys 7 more. How many gifts do they now have?','["22", "24", "26", "20"]'::jsonb,'22'),
('p342','Number puzzles','medium','A box contains 15 packets with 7 chocolates each. How many chocolates are in the box?','["105", "116", "127", "94"]'::jsonb,'105'),
('p344','Logic','medium','Complete the sequence: 15, 22, 29, 36, ?','["43", "47", "51", "39"]'::jsonb,'43'),
('p345','Number puzzles','medium','A journey begins at 10:24 and ends at 11:25. How many minutes does it take?','["61", "67", "73", "55"]'::jsonb,'61'),
('p348','Logic','hard','Find the next number: 15, 20, 27, 36, ?','["47", "52", "57", "42"]'::jsonb,'47'),
('p349','Number puzzles','medium','You need 5 identical items at £10 each. You pay with £72. How much change do you receive? Enter pounds.','["22", "24", "26", "20"]'::jsonb,'22'),
('p352','Number puzzles','medium','A box contains 16 packets with 8 chocolates each. How many chocolates are in the box?','["128", "141", "154", "115"]'::jsonb,'128'),
('p353','Number puzzles','hard','A £320 item is discounted by 30%. What is the sale price in pounds?','["224", "246", "268", "202"]'::jsonb,'224'),
('p356','Logic','hard','Three consecutive whole numbers add up to 63. What is the largest?','["22", "24", "26", "20"]'::jsonb,'22'),
('p357','Number puzzles','easy','You have 56 sweets. You give 8 away. How many remain?','["48", "53", "58", "43"]'::jsonb,'48'),
('p360','Number puzzles','hard','What is 22 squared minus 21 squared?','["43", "47", "51", "39"]'::jsonb,'43'),
('p361','Number puzzles','easy','A family has 17 gifts and buys 9 more. How many gifts do they now have?','["26", "29", "32", "23"]'::jsonb,'26'),
('p364','Logic','medium','Complete the sequence: 17, 26, 35, 44, ?','["53", "58", "63", "48"]'::jsonb,'53'),
('p367','Number puzzles','easy','You have 60 sweets. You give 9 away. How many remain?','["51", "56", "61", "46"]'::jsonb,'51'),
('p368','Logic','hard','Find the next number: 17, 24, 33, 44, ?','["57", "63", "69", "51"]'::jsonb,'57'),
('p371','Number puzzles','easy','A family has 18 gifts and buys 10 more. How many gifts do they now have?','["28", "31", "34", "25"]'::jsonb,'28'),
('p372','Number puzzles','medium','A box contains 18 packets with 10 chocolates each. How many chocolates are in the box?','["180", "198", "216", "162"]'::jsonb,'180'),
('p375','Number puzzles','medium','A journey begins at 10:45 and ends at 11:55. How many minutes does it take?','["70", "77", "84", "63"]'::jsonb,'70'),
('p376','Logic','hard','Three consecutive whole numbers add up to 69. What is the largest?','["24", "26", "28", "22"]'::jsonb,'24'),
('p379','Number puzzles','medium','You need 3 identical items at £6 each. You pay with £43. How much change do you receive? Enter pounds.','["25", "28", "31", "22"]'::jsonb,'25'),
('p380','Number puzzles','hard','What is 24 squared minus 23 squared?','["47", "52", "57", "42"]'::jsonb,'47'),
('p383','Number puzzles','hard','A £380 item is discounted by 45%. What is the sale price in pounds?','["209", "230", "251", "188"]'::jsonb,'209'),
('p384','Logic','medium','Complete the sequence: 19, 22, 25, 28, ?','["31", "34", "37", "28"]'::jsonb,'31'),
('p386','Logic','hard','Three consecutive whole numbers add up to 72. What is the largest?','["25", "28", "31", "22"]'::jsonb,'25'),
('p387','Number puzzles','easy','You have 60 sweets. You give 3 away. How many remain?','["57", "63", "69", "51"]'::jsonb,'57'),
('p390','Number puzzles','hard','What is 25 squared minus 24 squared?','["49", "54", "59", "44"]'::jsonb,'49'),
('p391','Number puzzles','easy','A family has 20 gifts and buys 4 more. How many gifts do they now have?','["24", "26", "28", "22"]'::jsonb,'24'),
('p394','Logic','medium','Complete the sequence: 20, 24, 28, 32, ?','["36", "40", "44", "32"]'::jsonb,'36'),
('p395','Number puzzles','medium','A journey begins at 10:59 and ends at 12:15. How many minutes does it take?','["76", "84", "92", "68"]'::jsonb,'76'),
('p398','Logic','hard','Find the next number: 20, 30, 42, 56, ?','["72", "79", "86", "65"]'::jsonb,'72'),
('p399','Number puzzles','medium','You need 5 identical items at £8 each. You pay with £67. How much change do you receive? Enter pounds.','["27", "30", "33", "24"]'::jsonb,'27'),
('p402','Number puzzles','medium','A box contains 21 packets with 5 chocolates each. How many chocolates are in the box?','["105", "116", "127", "94"]'::jsonb,'105'),
('p403','Number puzzles','hard','A £420 item is discounted by 10%. What is the sale price in pounds?','["378", "416", "454", "340"]'::jsonb,'378'),
('p405','Number puzzles','medium','A journey begins at 11:06 and ends at 12:25. How many minutes does it take?','["79", "87", "95", "71"]'::jsonb,'79'),
('p406','Logic','hard','Three consecutive whole numbers add up to 78. What is the largest?','["27", "30", "33", "24"]'::jsonb,'27'),
('p409','Number puzzles','medium','You need 6 identical items at £9 each. You pay with £82. How much change do you receive? Enter pounds.','["28", "31", "34", "25"]'::jsonb,'28'),
('p410','Number puzzles','hard','What is 27 squared minus 26 squared?','["53", "58", "63", "48"]'::jsonb,'53'),
('p413','Number puzzles','hard','A £440 item is discounted by 15%. What is the sale price in pounds?','["374", "411", "448", "337"]'::jsonb,'374'),
('p414','Logic','medium','Complete the sequence: 22, 28, 34, 40, ?','["46", "51", "56", "41"]'::jsonb,'46'),
('p417','Number puzzles','easy','You have 72 sweets. You give 6 away. How many remain?','["66", "73", "80", "59"]'::jsonb,'66'),
('p418','Logic','hard','Find the next number: 22, 25, 30, 37, ?','["46", "51", "56", "41"]'::jsonb,'46'),
('p421','Number puzzles','easy','A family has 23 gifts and buys 7 more. How many gifts do they now have?','["30", "33", "36", "27"]'::jsonb,'30'),
('p422','Number puzzles','medium','A box contains 23 packets with 7 chocolates each. How many chocolates are in the box?','["161", "177", "193", "145"]'::jsonb,'161'),
('p425','Number puzzles','medium','A journey begins at 11:20 and ends at 12:45. How many minutes does it take?','["85", "94", "103", "76"]'::jsonb,'85'),
('p428','Logic','hard','Find the next number: 23, 27, 33, 41, ?','["51", "56", "61", "46"]'::jsonb,'51'),
('p429','Number puzzles','medium','You need 3 identical items at £11 each. You pay with £63. How much change do you receive? Enter pounds.','["30", "33", "36", "27"]'::jsonb,'30'),
('p432','Number puzzles','medium','A box contains 24 packets with 8 chocolates each. How many chocolates are in the box?','["192", "211", "230", "173"]'::jsonb,'192'),
('p433','Number puzzles','hard','A £480 item is discounted by 25%. What is the sale price in pounds?','["360", "396", "432", "324"]'::jsonb,'360'),
('p436','Logic','hard','Three consecutive whole numbers add up to 87. What is the largest?','["30", "33", "36", "27"]'::jsonb,'30'),
('p437','Number puzzles','easy','You have 80 sweets. You give 8 away. How many remain?','["72", "79", "86", "65"]'::jsonb,'72'),
('p440','Number puzzles','hard','What is 30 squared minus 29 squared?','["59", "65", "71", "53"]'::jsonb,'59'),
('p441','Number puzzles','easy','A family has 25 gifts and buys 9 more. How many gifts do they now have?','["34", "37", "40", "31"]'::jsonb,'34'),
('p444','Logic','medium','Complete the sequence: 25, 34, 43, 52, ?','["61", "67", "73", "55"]'::jsonb,'61'),
('p445','Number puzzles','medium','A journey begins at 11:34 and ends at 13:05. How many minutes does it take?','["91", "100", "109", "82"]'::jsonb,'91'),
('p447','Number puzzles','easy','You have 84 sweets. You give 9 away. How many remain?','["75", "83", "91", "67"]'::jsonb,'75'),
('p448','Logic','hard','Find the next number: 25, 31, 39, 49, ?','["61", "67", "73", "55"]'::jsonb,'61'),
('p451','Number puzzles','easy','A family has 26 gifts and buys 10 more. How many gifts do they now have?','["36", "40", "44", "32"]'::jsonb,'36'),
('p452','Number puzzles','medium','A box contains 26 packets with 10 chocolates each. How many chocolates are in the box?','["260", "286", "312", "234"]'::jsonb,'260'),
('p455','Number puzzles','medium','A journey begins at 11:41 and ends at 13:15. How many minutes does it take?','["94", "103", "112", "85"]'::jsonb,'94'),
('p456','Logic','hard','Three consecutive whole numbers add up to 93. What is the largest?','["32", "35", "38", "29"]'::jsonb,'32'),
('p459','Number puzzles','medium','You need 6 identical items at £7 each. You pay with £75. How much change do you receive? Enter pounds.','["33", "36", "39", "30"]'::jsonb,'33'),
('p460','Number puzzles','hard','What is 32 squared minus 31 squared?','["63", "69", "75", "57"]'::jsonb,'63'),
('p463','Number puzzles','hard','A £540 item is discounted by 40%. What is the sale price in pounds?','["324", "356", "388", "292"]'::jsonb,'324'),
('p464','Logic','medium','Complete the sequence: 27, 30, 33, 36, ?','["39", "43", "47", "35"]'::jsonb,'39'),
('p466','Logic','hard','Three consecutive whole numbers add up to 96. What is the largest?','["33", "36", "39", "30"]'::jsonb,'33'),
('p467','Number puzzles','easy','You have 84 sweets. You give 3 away. How many remain?','["81", "89", "97", "73"]'::jsonb,'81'),
('p470','Number puzzles','hard','What is 33 squared minus 32 squared?','["65", "72", "79", "58"]'::jsonb,'65'),
('p471','Number puzzles','easy','A family has 28 gifts and buys 4 more. How many gifts do they now have?','["32", "35", "38", "29"]'::jsonb,'32'),
('p474','Logic','medium','Complete the sequence: 28, 32, 36, 40, ?','["44", "48", "52", "40"]'::jsonb,'44'),
('p475','Number puzzles','medium','A journey begins at 11:55 and ends at 13:35. How many minutes does it take?','["100", "110", "120", "90"]'::jsonb,'100'),
('p478','Logic','hard','Find the next number: 28, 37, 48, 61, ?','["76", "84", "92", "68"]'::jsonb,'76'),
('p479','Number puzzles','medium','You need 3 identical items at £9 each. You pay with £62. How much change do you receive? Enter pounds.','["35", "39", "43", "31"]'::jsonb,'35'),
('p482','Number puzzles','medium','A box contains 29 packets with 5 chocolates each. How many chocolates are in the box?','["145", "160", "175", "130"]'::jsonb,'145'),
('p483','Number puzzles','hard','A £580 item is discounted by 50%. What is the sale price in pounds?','["290", "319", "348", "261"]'::jsonb,'290'),
('p486','Logic','hard','Three consecutive whole numbers add up to 102. What is the largest?','["35", "39", "43", "31"]'::jsonb,'35'),
('p489','Number puzzles','medium','You need 4 identical items at £10 each. You pay with £76. How much change do you receive? Enter pounds.','["36", "40", "44", "32"]'::jsonb,'36'),
('p490','Number puzzles','hard','What is 35 squared minus 34 squared?','["69", "76", "83", "62"]'::jsonb,'69'),
('p493','Number puzzles','hard','A £600 item is discounted by 10%. What is the sale price in pounds?','["540", "594", "648", "486"]'::jsonb,'540'),
('p494','Logic','medium','Complete the sequence: 30, 36, 42, 48, ?','["54", "59", "64", "49"]'::jsonb,'54'),
('p497','Number puzzles','easy','You have 96 sweets. You give 6 away. How many remain?','["90", "99", "108", "81"]'::jsonb,'90'),
('p498','Logic','hard','Find the next number: 30, 32, 36, 42, ?','["50", "55", "60", "45"]'::jsonb,'50'),
('p501','Number puzzles','easy','A family has 31 gifts and buys 7 more. How many gifts do they now have?','["38", "42", "46", "34"]'::jsonb,'38'),
('p502','Number puzzles','medium','A box contains 31 packets with 7 chocolates each. How many chocolates are in the box?','["217", "239", "261", "195"]'::jsonb,'217'),
('p505','Number puzzles','medium','A journey begins at 12:16 and ends at 14:05. How many minutes does it take?','["109", "120", "131", "98"]'::jsonb,'109'),
('p506','Logic','hard','Three consecutive whole numbers add up to 108. What is the largest?','["37", "41", "45", "33"]'::jsonb,'37'),
('p508','Logic','hard','Find the next number: 31, 34, 39, 46, ?','["55", "61", "67", "49"]'::jsonb,'55'),
('p509','Number puzzles','medium','You need 6 identical items at £5 each. You pay with £68. How much change do you receive? Enter pounds.','["38", "42", "46", "34"]'::jsonb,'38'),
('p512','Number puzzles','medium','A box contains 32 packets with 8 chocolates each. How many chocolates are in the box?','["256", "282", "308", "230"]'::jsonb,'256'),
('p513','Number puzzles','hard','A £640 item is discounted by 20%. What is the sale price in pounds?','["512", "563", "614", "461"]'::jsonb,'512'),
('p516','Logic','hard','Three consecutive whole numbers add up to 111. What is the largest?','["38", "42", "46", "34"]'::jsonb,'38'),
('p517','Number puzzles','easy','You have 104 sweets. You give 8 away. How many remain?','["96", "106", "116", "86"]'::jsonb,'96'),
('p520','Number puzzles','hard','What is 38 squared minus 37 squared?','["75", "83", "91", "67"]'::jsonb,'75'),
('p521','Number puzzles','easy','A family has 33 gifts and buys 9 more. How many gifts do they now have?','["42", "46", "50", "38"]'::jsonb,'42'),
('p524','Logic','medium','Complete the sequence: 33, 42, 51, 60, ?','["69", "76", "83", "62"]'::jsonb,'69'),
('p525','Number puzzles','medium','A journey begins at 12:30 and ends at 14:25. How many minutes does it take?','["115", "127", "139", "103"]'::jsonb,'115'),
('p527','Number puzzles','easy','You have 108 sweets. You give 9 away. How many remain?','["99", "109", "119", "89"]'::jsonb,'99'),
('p528','Logic','hard','Find the next number: 33, 38, 45, 54, ?','["65", "72", "79", "58"]'::jsonb,'65'),
('p531','Number puzzles','easy','A family has 34 gifts and buys 10 more. How many gifts do they now have?','["44", "48", "52", "40"]'::jsonb,'44'),
('p532','Number puzzles','medium','A box contains 34 packets with 10 chocolates each. How many chocolates are in the box?','["340", "374", "408", "306"]'::jsonb,'340'),
('p535','Number puzzles','medium','A journey begins at 12:37 and ends at 14:35. How many minutes does it take?','["118", "130", "142", "106"]'::jsonb,'118'),
('p536','Logic','hard','Three consecutive whole numbers add up to 117. What is the largest?','["40", "44", "48", "36"]'::jsonb,'40'),
('p539','Number puzzles','medium','You need 4 identical items at £8 each. You pay with £73. How much change do you receive? Enter pounds.','["41", "45", "49", "37"]'::jsonb,'41'),
('p540','Number puzzles','hard','What is 40 squared minus 39 squared?','["79", "87", "95", "71"]'::jsonb,'79'),
('p543','Number puzzles','hard','A £700 item is discounted by 35%. What is the sale price in pounds?','["455", "501", "547", "409"]'::jsonb,'455'),
('p544','Logic','medium','Complete the sequence: 35, 38, 41, 44, ?','["47", "52", "57", "42"]'::jsonb,'47'),
('p547','Number puzzles','easy','You have 108 sweets. You give 3 away. How many remain?','["105", "116", "127", "94"]'::jsonb,'105'),
('p550','Number puzzles','hard','What is 41 squared minus 40 squared?','["81", "89", "97", "73"]'::jsonb,'81'),
('p551','Number puzzles','easy','A family has 36 gifts and buys 4 more. How many gifts do they now have?','["40", "44", "48", "36"]'::jsonb,'40'),
('p554','Logic','medium','Complete the sequence: 36, 40, 44, 48, ?','["52", "57", "62", "47"]'::jsonb,'52'),
('p555','Number puzzles','medium','A journey begins at 12:51 and ends at 14:55. How many minutes does it take?','["124", "136", "148", "112"]'::jsonb,'124'),
('p558','Logic','hard','Find the next number: 36, 44, 54, 66, ?','["80", "88", "96", "72"]'::jsonb,'80'),
('p559','Number puzzles','medium','You need 6 identical items at £10 each. You pay with £103. How much change do you receive? Enter pounds.','["43", "47", "51", "39"]'::jsonb,'43'),
('p562','Number puzzles','medium','A box contains 37 packets with 5 chocolates each. How many chocolates are in the box?','["185", "204", "223", "166"]'::jsonb,'185'),
('p563','Number puzzles','hard','A £740 item is discounted by 45%. What is the sale price in pounds?','["407", "448", "489", "366"]'::jsonb,'407'),
('p566','Logic','hard','Three consecutive whole numbers add up to 126. What is the largest?','["43", "47", "51", "39"]'::jsonb,'43'),
('p567','Number puzzles','easy','You have 116 sweets. You give 5 away. How many remain?','["111", "122", "133", "100"]'::jsonb,'111'),
('p569','Number puzzles','medium','You need 7 identical items at £11 each. You pay with £121. How much change do you receive? Enter pounds.','["44", "48", "52", "40"]'::jsonb,'44'),
('p570','Number puzzles','hard','What is 43 squared minus 42 squared?','["85", "94", "103", "76"]'::jsonb,'85'),
('p573','Number puzzles','hard','A £760 item is discounted by 50%. What is the sale price in pounds?','["380", "418", "456", "342"]'::jsonb,'380'),
('p574','Logic','medium','Complete the sequence: 38, 44, 50, 56, ?','["62", "68", "74", "56"]'::jsonb,'62'),
('p577','Number puzzles','easy','You have 120 sweets. You give 6 away. How many remain?','["114", "125", "136", "103"]'::jsonb,'114'),
('p578','Logic','hard','Find the next number: 38, 48, 60, 74, ?','["90", "99", "108", "81"]'::jsonb,'90'),
('p581','Number puzzles','easy','A family has 39 gifts and buys 7 more. How many gifts do they now have?','["46", "51", "56", "41"]'::jsonb,'46'),
('p582','Number puzzles','medium','A box contains 39 packets with 7 chocolates each. How many chocolates are in the box?','["273", "300", "327", "246"]'::jsonb,'273'),
('p585','Number puzzles','medium','A journey begins at 13:12 and ends at 15:25. How many minutes does it take?','["133", "146", "159", "120"]'::jsonb,'133'),
('p586','Logic','hard','Three consecutive whole numbers add up to 132. What is the largest?','["45", "50", "55", "40"]'::jsonb,'45'),
('p588','Logic','hard','Find the next number: 39, 41, 45, 51, ?','["59", "65", "71", "53"]'::jsonb,'59'),
('p589','Number puzzles','medium','You need 4 identical items at £6 each. You pay with £70. How much change do you receive? Enter pounds.','["46", "51", "56", "41"]'::jsonb,'46'),
('p592','Number puzzles','medium','A box contains 40 packets with 8 chocolates each. How many chocolates are in the box?','["320", "352", "384", "288"]'::jsonb,'320'),
('p593','Number puzzles','hard','A £800 item is discounted by 15%. What is the sale price in pounds?','["680", "748", "816", "612"]'::jsonb,'680'),
('p596','Logic','hard','Three consecutive whole numbers add up to 135. What is the largest?','["46", "51", "56", "41"]'::jsonb,'46'),
('p597','Number puzzles','easy','You have 128 sweets. You give 8 away. How many remain?','["120", "132", "144", "108"]'::jsonb,'120'),
('p600','Number puzzles','hard','What is 46 squared minus 45 squared?','["91", "100", "109", "82"]'::jsonb,'91'),
('p601','Number puzzles','easy','A family has 41 gifts and buys 9 more. How many gifts do they now have?','["50", "55", "60", "45"]'::jsonb,'50'),
('p604','Logic','medium','Complete the sequence: 41, 50, 59, 68, ?','["77", "85", "93", "69"]'::jsonb,'77'),
('p605','Number puzzles','medium','A journey begins at 13:26 and ends at 15:45. How many minutes does it take?','["139", "153", "167", "125"]'::jsonb,'139'),
('p608','Logic','hard','Find the next number: 41, 45, 51, 59, ?','["69", "76", "83", "62"]'::jsonb,'69'),
('p611','Number puzzles','easy','A family has 42 gifts and buys 10 more. How many gifts do they now have?','["52", "57", "62", "47"]'::jsonb,'52'),
('p612','Number puzzles','medium','A box contains 42 packets with 10 chocolates each. How many chocolates are in the box?','["420", "462", "504", "378"]'::jsonb,'420'),
('p615','Number puzzles','medium','A journey begins at 13:33 and ends at 15:55. How many minutes does it take?','["142", "156", "170", "128"]'::jsonb,'142'),
('p616','Logic','hard','Three consecutive whole numbers add up to 141. What is the largest?','["48", "53", "58", "43"]'::jsonb,'48'),
('p619','Number puzzles','medium','You need 7 identical items at £9 each. You pay with £112. How much change do you receive? Enter pounds.','["49", "54", "59", "44"]'::jsonb,'49'),
('p620','Number puzzles','hard','What is 48 squared minus 47 squared?','["95", "105", "115", "85"]'::jsonb,'95'),
('p623','Christmas','hard','A shop sells 4 boxes of ornaments at £8 per box. Everything is reduced by 25%. What is the total price in pounds?','["24", "26", "28", "22"]'::jsonb,'24'),
('p624','Christmas','easy','There are 5 stockings with 3 treats in each. How many treats are there?','["15", "17", "19", "13"]'::jsonb,'15'),
('p627','Christmas','easy','There are 6 stockings with 4 treats in each. How many treats are there?','["24", "26", "28", "22"]'::jsonb,'24'),
('p630','Christmas','easy','There are 7 stockings with 5 treats in each. How many treats are there?','["35", "39", "43", "31"]'::jsonb,'35'),
('p631','Christmas','medium','A Christmas party has 35 mince pies to share equally between 7 guests. How many does each guest receive?','["5", "6", "7", "4"]'::jsonb,'5'),
('p634','Christmas','medium','A Christmas party has 16 mince pies to share equally between 8 guests. How many does each guest receive?','["2", "3", "4", "1"]'::jsonb,'2'),
('p635','Christmas','hard','A shop sells 8 boxes of ornaments at £8 per box. Everything is reduced by 25%. What is the total price in pounds?','["48", "53", "58", "43"]'::jsonb,'48'),
('p638','Christmas','hard','A shop sells 9 boxes of ornaments at £12 per box. Everything is reduced by 25%. What is the total price in pounds?','["81", "89", "97", "73"]'::jsonb,'81'),
('p639','Christmas','easy','There are 10 stockings with 4 treats in each. How many treats are there?','["40", "44", "48", "36"]'::jsonb,'40'),
('p642','Christmas','easy','There are 11 stockings with 5 treats in each. How many treats are there?','["55", "61", "67", "49"]'::jsonb,'55'),
('p643','Christmas','medium','A Christmas party has 55 mince pies to share equally between 11 guests. How many does each guest receive?','["5", "6", "7", "4"]'::jsonb,'5'),
('p646','Christmas','medium','A Christmas party has 24 mince pies to share equally between 12 guests. How many does each guest receive?','["2", "3", "4", "1"]'::jsonb,'2'),
('p647','Christmas','hard','A shop sells 12 boxes of ornaments at £8 per box. Everything is reduced by 25%. What is the total price in pounds?','["72", "79", "86", "65"]'::jsonb,'72'),
('p649','Christmas','medium','A Christmas party has 39 mince pies to share equally between 13 guests. How many does each guest receive?','["3", "4", "5", "2"]'::jsonb,'3'),
('p650','Christmas','hard','A shop sells 13 boxes of ornaments at £12 per box. Everything is reduced by 25%. What is the total price in pounds?','["117", "129", "141", "105"]'::jsonb,'117'),
('p653','Christmas','hard','A shop sells 14 boxes of ornaments at £16 per box. Everything is reduced by 25%. What is the total price in pounds?','["168", "185", "202", "151"]'::jsonb,'168'),
('p654','Christmas','easy','There are 15 stockings with 5 treats in each. How many treats are there?','["75", "83", "91", "67"]'::jsonb,'75'),
('p657','Christmas','easy','There are 16 stockings with 2 treats in each. How many treats are there?','["32", "35", "38", "29"]'::jsonb,'32'),
('p658','Christmas','medium','A Christmas party has 32 mince pies to share equally between 16 guests. How many does each guest receive?','["2", "3", "4", "1"]'::jsonb,'2'),
('p661','Christmas','medium','A Christmas party has 51 mince pies to share equally between 17 guests. How many does each guest receive?','["3", "4", "5", "2"]'::jsonb,'3'),
('p662','Christmas','hard','A shop sells 17 boxes of ornaments at £12 per box. Everything is reduced by 25%. What is the total price in pounds?','["153", "168", "183", "138"]'::jsonb,'153'),
('p665','Christmas','hard','A shop sells 18 boxes of ornaments at £16 per box. Everything is reduced by 25%. What is the total price in pounds?','["216", "238", "260", "194"]'::jsonb,'216'),
('p666','Christmas','easy','There are 19 stockings with 5 treats in each. How many treats are there?','["95", "105", "115", "85"]'::jsonb,'95'),
('p669','Christmas','easy','There are 20 stockings with 2 treats in each. How many treats are there?','["40", "44", "48", "36"]'::jsonb,'40'),
('p672','Christmas','easy','There are 21 stockings with 3 treats in each. How many treats are there?','["63", "69", "75", "57"]'::jsonb,'63'),
('p673','Christmas','medium','A Christmas party has 63 mince pies to share equally between 21 guests. How many does each guest receive?','["3", "4", "5", "2"]'::jsonb,'3'),
('p676','Christmas','medium','A Christmas party has 88 mince pies to share equally between 22 guests. How many does each guest receive?','["4", "5", "6", "3"]'::jsonb,'4'),
('p677','Christmas','hard','A shop sells 22 boxes of ornaments at £16 per box. Everything is reduced by 25%. What is the total price in pounds?','["264", "290", "316", "238"]'::jsonb,'264'),
('p680','Christmas','hard','A shop sells 23 boxes of ornaments at £20 per box. Everything is reduced by 25%. What is the total price in pounds?','["345", "380", "415", "310"]'::jsonb,'345'),
('p681','Christmas','easy','There are 24 stockings with 2 treats in each. How many treats are there?','["48", "53", "58", "43"]'::jsonb,'48'),
('p684','Christmas','easy','There are 25 stockings with 3 treats in each. How many treats are there?','["75", "83", "91", "67"]'::jsonb,'75'),
('p685','Christmas','medium','A Christmas party has 75 mince pies to share equally between 25 guests. How many does each guest receive?','["3", "4", "5", "2"]'::jsonb,'3'),
('p688','Christmas','medium','A Christmas party has 104 mince pies to share equally between 26 guests. How many does each guest receive?','["4", "5", "6", "3"]'::jsonb,'4'),
('p691','Christmas','medium','A Christmas party has 135 mince pies to share equally between 27 guests. How many does each guest receive?','["5", "6", "7", "4"]'::jsonb,'5'),
('p692','Christmas','hard','A shop sells 27 boxes of ornaments at £20 per box. Everything is reduced by 25%. What is the total price in pounds?','["405", "446", "487", "364"]'::jsonb,'405'),
('p695','Christmas','hard','A shop sells 28 boxes of ornaments at £8 per box. Everything is reduced by 25%. What is the total price in pounds?','["168", "185", "202", "151"]'::jsonb,'168'),
('p696','Christmas','easy','There are 29 stockings with 3 treats in each. How many treats are there?','["87", "96", "105", "78"]'::jsonb,'87'),
('p699','Christmas','easy','There are 30 stockings with 4 treats in each. How many treats are there?','["120", "132", "144", "108"]'::jsonb,'120'),
('p700','Christmas','medium','A Christmas party has 120 mince pies to share equally between 30 guests. How many does each guest receive?','["4", "5", "6", "3"]'::jsonb,'4'),
('p703','Christmas','medium','A Christmas party has 155 mince pies to share equally between 31 guests. How many does each guest receive?','["5", "6", "7", "4"]'::jsonb,'5'),
('p704','Christmas','hard','A shop sells 31 boxes of ornaments at £20 per box. Everything is reduced by 25%. What is the total price in pounds?','["465", "512", "559", "418"]'::jsonb,'465'),
('p707','Christmas','hard','A shop sells 32 boxes of ornaments at £8 per box. Everything is reduced by 25%. What is the total price in pounds?','["192", "211", "230", "173"]'::jsonb,'192'),
('p708','Christmas','easy','There are 33 stockings with 3 treats in each. How many treats are there?','["99", "109", "119", "89"]'::jsonb,'99'),
('p710','Christmas','hard','A shop sells 33 boxes of ornaments at £12 per box. Everything is reduced by 25%. What is the total price in pounds?','["297", "327", "357", "267"]'::jsonb,'297'),
('Sport-0','Sport','easy','How many players start on a football team?','["11", "10", "9", "12"]'::jsonb,'11'),
('Sport-1','Sport','easy','Which sport uses a shuttlecock?','["badminton", "Tennis", "Squash", "Table tennis"]'::jsonb,'badminton'),
('Sport-4','Sport','easy','In tennis, what is the term for zero points?','["love", "Nil", "Duck", "Deuce"]'::jsonb,'love'),
('Sport-6','Sport','medium','How many points is a try worth in rugby union?','["5", "3", "4", "7"]'::jsonb,'5'),
('Sport-8','Sport','medium','In snooker, which colour is worth seven points?','["black", "Pink", "Blue", "Green"]'::jsonb,'black'),
('Sport-11','Sport','medium','How many rings are on the Olympic flag?','["5", "4", "6", "7"]'::jsonb,'5'),
('Sport-12','Sport','hard','How many players are on court for one netball team?','["7", "5", "6", "9"]'::jsonb,'7'),
('Sport-15','Sport','hard','What is the distance of a marathon in kilometres, rounded to one decimal place?','["42.2", "40.0", "41.2", "43.5"]'::jsonb,'42.2'),
('Sport-16','Sport','hard','In fencing, which weapon has a target area covering the whole body?','["epee", "Foil", "Sabre", "Rapier"]'::jsonb,'epee'),
('Geography-0','Geography','easy','What is the capital of Italy?','["rome", "Milan", "Naples", "Venice"]'::jsonb,'rome'),
('Geography-2','Geography','easy','Which ocean lies to the west of Britain?','["atlantic", "Indian", "Pacific", "Arctic"]'::jsonb,'atlantic'),
('Geography-4','Geography','easy','What country is shaped like a boot?','["italy", "Greece", "Spain", "Portugal"]'::jsonb,'italy'),
('Geography-6','Geography','medium','What is the capital of Australia?','["canberra", "Sydney", "Melbourne", "Perth"]'::jsonb,'canberra'),
('Geography-8','Geography','medium','Which country is Lisbon the capital of?','["portugal", "Spain", "Italy", "France"]'::jsonb,'portugal'),
('Geography-10','Geography','medium','What is the capital of Switzerland?','["bern", "Geneva", "Zurich", "Basel"]'::jsonb,'bern'),
('Geography-12','Geography','hard','What is the capital of Finland?','["helsinki", "Oslo", "Stockholm", "Tallinn"]'::jsonb,'helsinki'),
('Geography-14','Geography','hard','Which country surrounds the independent state of Lesotho?','["south africa", "Namibia", "Botswana", "Mozambique"]'::jsonb,'south africa'),
('Geography-16','Geography','hard','Which sea lies between Italy and Croatia?','["adriatic", "Baltic", "Aegean", "Black Sea"]'::jsonb,'adriatic'),
('Music-0','Music','easy','Which instrument has six strings in its standard form?','["guitar", "Flute", "Piano", "Trumpet"]'::jsonb,'guitar'),
('Music-2','Music','easy','Which instrument uses a bow and is held under the chin?','["violin", "Trumpet", "Cello", "Clarinet"]'::jsonb,'violin'),
('Music-4','Music','easy','Which instrument has white and black keys?','["piano", "Violin", "Drums", "Flute"]'::jsonb,'piano'),
('Music-6','Music','medium','Which band released the song Bohemian Rhapsody?','["queen", "ABBA", "The Beatles", "Fleetwood Mac"]'::jsonb,'queen'),
('Music-8','Music','medium','Who composed The Four Seasons?','["vivaldi", "Bach", "Mozart", "Beethoven"]'::jsonb,'vivaldi'),
('Music-10','Music','medium','What musical term means gradually getting louder?','["crescendo", "Diminuendo", "Adagio", "Staccato"]'::jsonb,'crescendo'),
('Music-12','Music','hard','Who composed the opera The Magic Flute?','["mozart", "Verdi", "Wagner", "Puccini"]'::jsonb,'mozart'),
('Music-14','Music','hard','Which composer wrote the orchestral suite The Planets?','["holst", "Elgar", "Britten", "Handel"]'::jsonb,'holst'),
('Music-16','Music','hard','Which instrument has the lowest pitch in a standard string quartet?','["cello", "Viola", "Violin", "Double bass"]'::jsonb,'cello'),
('Film-0','Film','easy','What is the name of the cowboy toy in Toy Story?','["woody", "Buzz", "Rex", "Andy"]'::jsonb,'woody'),
('Film-2','Film','easy','What is the name of the snowman in Frozen?','["olaf", "Sven", "Kristoff", "Hans"]'::jsonb,'olaf'),
('Film-5','Film','easy','Which fictional spy is known as 007?','["james bond", "Jason Bourne", "Ethan Hunt", "Sherlock Holmes"]'::jsonb,'james bond'),
('Film-6','Film','medium','Who directed Jurassic Park (1993)?','["spielberg", "George Lucas", "Ridley Scott", "James Cameron"]'::jsonb,'spielberg'),
('Film-8','Film','medium','Which film features the character Marty McFly?','["back to the future", "Ghostbusters", "The Goonies", "E.T."]'::jsonb,'back to the future'),
('Film-10','Film','medium','Who plays Indiana Jones in Raiders of the Lost Ark?','["harrison ford", "Tom Cruise", "Brad Pitt", "Sean Connery"]'::jsonb,'harrison ford'),
('Film-12','Film','hard','Who directed the 2001 film The Lord of the Rings: The Fellowship of the Ring?','["peter jackson", "Steven Spielberg", "Christopher Nolan", "Ridley Scott"]'::jsonb,'peter jackson'),
('Film-14','Film','hard','Which actor played Gandalf in Peter Jackson’s Lord of the Rings trilogy?','["ian mckellen", "Patrick Stewart", "Christopher Lee", "Michael Gambon"]'::jsonb,'ian mckellen'),
('Film-16','Film','hard','Which 1975 film is about a great white shark?','["jaws", "The Deep", "Orca", "Piranha"]'::jsonb,'jaws');

create function public.family_speed_new(settings text) returns jsonb
language plpgsql security invoker set search_path='' as $$
declare cfg jsonb:=settings::jsonb; n int; duration int; deck jsonb;
begin
 n:=(cfg->>'length')::int;duration:=(cfg->>'seconds')::int;
 if n is null or n not between 2 and 20 or duration is null or duration not in (5,10,15,20,30,45,60) or coalesce(cfg->>'variant','') not in ('fast','buzzer') or coalesce(cfg->>'difficulty','') not in ('mixed','easy','medium','hard') or coalesce(cfg->>'category','')='' then raise exception 'Invalid speed quiz settings'; end if;
 select coalesce(jsonb_agg(id),'[]'::jsonb) into deck from (select id from public.family_speed_questions where (cfg->>'category'='Mixed' or category=cfg->>'category') and (cfg->>'difficulty'='mixed' or level=cfg->>'difficulty') order by random() limit n) q;
 if jsonb_array_length(deck)<n then raise exception 'Not enough multiple-choice questions for these settings. Choose Mixed or fewer questions.'; end if;
 return jsonb_build_object('deck',deck,'idx',-1,'phase','idle','answers','{}'::jsonb,'turn',null,'turn_until',null);
end;$$;
revoke execute on function public.family_speed_new(text) from public,anon,authenticated;
grant execute on function public.family_speed_new(text) to service_role;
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
  s.lobby_open:=false;s.invite:=p->>'invite';if k='speed' then s.speed:=public.family_speed_new(s.invite);end if;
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
  s.invite:=p->>'invite'; s.started_at:=null;if k='speed' then s.speed:=public.family_speed_new(s.invite);end if;
  if act='reset' then s.round_no:=1; s.scores:='{}'; s.generation:=s.generation+1; else s.round_no:=s.round_no+1; end if;
  select coalesce(jsonb_object_agg(key,value||'{"ready":false}'::jsonb),'{}') into pl from jsonb_each(s.players);
  s.players:=pl;
 elsif act not in ('read','create','create_lobby') then raise exception 'Unknown action';
 end if;
 if act<>'read' or speed_changed then update public.family_sessions set speed=s.speed, names=s.names,lobby_open=s.lobby_open,players=s.players,scores=s.scores,invite=s.invite,started_at=s.started_at,round_no=s.round_no,generation=s.generation,updated_at=now() where code=c; end if;
 if k='speed' and s.speed is not null then
  sp:=s.speed;sp_public:=sp-'deck'-'answers';sp_public:=sp_public||jsonb_build_object('total',jsonb_array_length(sp->'deck'),'responded',(select coalesce(jsonb_agg(key),'[]') from jsonb_each(sp->'answers')),'mine',sp->'answers'->side,'server_now',clock_timestamp());
  if (sp->>'idx')::int>=0 then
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
