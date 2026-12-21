// Answers and hints are intentionally local. This is a cooperative party game.
window.PUZZLES=[
["easy","What has many keys but cannot open a single lock?","piano|a piano","Think of music."],
["easy","What gets wetter the more it dries?","towel|a towel","You use it after a shower."],
["easy","Rearrange LISTEN to make a word meaning no sound.","silent","The word starts with S."],
["easy","How many months of the year have at least 28 days?","12|twelve","Think about every month, not just February."],
["easy","What belongs to you, but other people use it more than you do?","name|my name|your name","What do people call you?"],
["easy","What has an eye but cannot see?","needle|a needle","It might have thread through it."],
["easy","Which number comes next: 2, 4, 8, 16, ?","32|thirty two","Double the previous number."],
["easy","What word becomes shorter when you add two letters to it?","short","Add ER."],
["easy","A farmer has 17 sheep. All but 9 run away. How many remain?","9|nine","All except nine."],
["easy","What runs around a garden but never moves?","fence|a fence","It marks the boundary."],
["medium","Decode 3-15-4-5 using A=1, B=2 and so on.","code","3 is C."],
["medium","A clock shows 3:15. How many minutes until 4:00?","45|forty five","There are 60 minutes in an hour."],
["medium","A box contains 6 red and 6 green socks. In darkness, how many must you take to guarantee a matching pair?","3|three","There are only two colours."],
["medium","Find the hidden number: 4, 9, 16, 25, 36, ?","49|forty nine","These are square numbers."],
["medium","What English word begins and ends with T and has T inside?","teapot|a teapot","Something used to make tea."],
["medium","Decode E L I N S T by rearranging the letters into a festive decoration.","tinsel","It sparkles."],
["medium","Two fathers and two sons share three mince pies. Everyone gets one. How many people are there?","3|three","One person is both a father and a son."],
["medium","I am a three-digit number. My tens digit is five. My hundreds digit is twice my units digit. My digits add to eleven. What number am I?","452","The units digit is 2."],
["medium","What is the only positive whole number that, spelled in English, has its letters in alphabetical order?","forty|40","Between thirty and fifty."],
["medium","Reverse the words, not the letters: FOUND BEEN HAS TREASURE THE. What is the message?","the treasure has been found","Start with THE."],
["hard","A gift costs £110 including a decoration. The gift costs £100 more than the decoration. How much does the decoration cost in pounds?","5|£5|5 pounds","If the decoration is x, the gift costs x+100."],
["hard","Decode Uifsf using a Caesar cipher in which each letter has moved forward one place.","there","U becomes T."],
["hard","A sequence reads 1, 11, 21, 1211, 111221. What comes next?","312211","Describe the previous term: three ones, two twos, one one."],
["hard","I have consecutive odd numbers that sum to 45. There are three of them. What is the middle number?","15|fifteen","The middle number is the average."],
["hard","You have two coins worth 30p together. One is not a 10p coin. What are the coins?","20p and 10p|10p and 20p|20 10|10 20|20p 10p|10p 20p","The other coin can be a 10p coin."],
["hard","How many times does the digit 9 appear in the whole numbers 1 through 100?","20|twenty","Count the ones and tens separately."],
["hard","A password is the smallest positive number divisible by 2, 3, 4, 5 and 6. What is it?","60|sixty","Find the least common multiple."],
["hard","Three boxes are labelled Apples, Oranges and Mixed. Every label is wrong. From which box should you draw one fruit to identify all three?","mixed|the mixed box|mixed box","The box labelled Mixed cannot contain mixed fruit."],
["hard","A number multiplied by itself is 81. What is the positive number?","9|nine","Think square roots."],
["medium","I am an odd number. Remove one letter from my English name and I become even. What number?","seven|7","Remove the S."],
["medium","Find the next letter: J, F, M, A, M, J, J, A, ?","s","Think of the months."],
["hard","A train leaves at 14:48 and arrives at 16:17. How many minutes was the journey?","89|eighty nine","72 minutes to 16:00, then another 17."],
["easy","What can travel around the world while staying in one corner?","stamp|a stamp|postage stamp","Look at an envelope."],
["medium","What number is half of a quarter of 80?","10|ten","A quarter is 20."],
["hard","What is 15 percent of 240?","36|thirty six","10% is 24, 5% is 12."],
["easy","What has a face and two hands but no arms or legs?","clock|a clock","Time will tell."],
["medium","What is the Roman numeral XL in ordinary numbers?","40|forty","L is 50, X before it subtracts 10."],
["hard","If five machines make five items in five minutes, how many minutes do 100 machines take to make 100 items?","5|five","Each machine makes one item in five minutes."],
["easy","What has a neck but no head?","bottle|a bottle","It can hold a drink."],
["medium","What number is represented by the binary digits 1010?","10|ten","8 + 2."]
];

// Christmas and general trivia. The category and puzzle-family fields let the
// route planner give every hunt a varied selection rather than repeated sums.
(function(){
 const P=window.PUZZLES;
 const add=(level,question,answer,hint,category='General knowledge',family=category)=>P.push([level,question,answer,hint,category,family]);
 const rows=[
 ['easy','What date is Christmas Day in the UK?','25 december|december 25|25th december|december 25th|25/12|25','It falls one day after Christmas Eve.'],
 ['easy','What is the name of the reindeer with the shiny red nose?','rudolph|rudolf','His name begins with R.'],
 ['easy','Which plant do people traditionally kiss underneath at Christmas?','mistletoe','It has white berries.'],
 ['easy','What is traditionally placed on top of a Christmas tree to represent the Star of Bethlehem?','star|a star','It shines in the night sky.'],
 ['easy','What day comes immediately after Christmas Day in Britain?','boxing day','It is on 26 December.'],
 ['easy','What white winter weather is often associated with Christmas?','snow','It falls in flakes.'],
 ['easy','What do people pull at a British Christmas dinner to find a paper hat and joke?','christmas cracker|christmas crackers|cracker|crackers','It makes a small bang.'],
 ['easy','What red-and-white striped sweet is shaped like a walking stick?','candy cane|a candy cane','Two words; it is made of sugar.'],
 ['easy','What bird is traditionally served as the main course at many British Christmas dinners?','turkey|a turkey','A large bird with a fan-shaped tail.'],
 ['easy','Which colour is traditionally paired with green in Christmas decorations?','red','The colour of Santa’s usual suit.'],
 ['easy','What fruit is famously left in many traditional Christmas stockings?','orange|an orange|satsuma|a satsuma','A round citrus fruit.'],
 ['easy','What kind of calendar counts the days leading up to Christmas?','advent calendar|an advent calendar|advent','It usually has numbered doors.'],
 ['easy','What are Santa’s little workshop helpers called?','elves|elf','They famously make toys.'],
 ['easy','What vehicle does Father Christmas traditionally travel in?','sleigh|a sleigh|sled','Reindeer pull it.'],
 ['easy','What is the snowman called in the animated Disney film Frozen?','olaf','His name begins with O.'],
 ['medium','What is the first name of Scrooge in A Christmas Carol?','ebenezer','It begins with E.'],
 ['medium','Which author wrote A Christmas Carol?','charles dickens|dickens','He also wrote Oliver Twist.'],
 ['medium','How many gifts are given on the first day in The Twelve Days of Christmas?','1|one','Just the partridge.'],
 ['medium','In The Twelve Days of Christmas, what kind of tree holds the partridge?','pear|pear tree|a pear tree','It bears a fruit.'],
 ['medium','What is the name of the boy accidentally left behind in Home Alone?','kevin|kevin mccallister','His first name begins with K.'],
 ['medium','Which composer wrote the music for The Nutcracker ballet?','tchaikovsky|pyotr tchaikovsky|peter tchaikovsky','He also composed Swan Lake.'],
 ['medium','What is the name of the Grinch’s dog?','max','Three letters.'],
 ['medium','What festive word means the four-week period leading up to Christmas in many Christian traditions?','advent','The same word appears on seasonal calendars.'],
 ['medium','Which country is credited with the modern Christmas tree tradition?','germany','It is a European country whose capital is Berlin.'],
 ['medium','What is the final day of the calendar year called?','new year’s eve|new years eve|new year eve|nye','It comes before New Year’s Day.'],
 ['medium','Who plays Buddy in the Christmas film Elf?','will ferrell|ferrell','He also starred in Anchorman.'],
 ['medium','What kind of pie is traditionally eaten in Britain at Christmas and filled with sweet mincemeat?','mince pie|mince pies','The name comes from the filling.'],
 ['medium','What is the name of the ballet featuring Clara and a toy soldier?','the nutcracker|nutcracker','It shares its name with a device for opening nuts.'],
 ['medium','How many sides does a typical snowflake have in its basic crystal symmetry?','6|six','The shape is hexagonal.'],
 ['medium','In the nativity story, what town is associated with the birth of Jesus?','bethlehem','It begins with B.'],
 ['hard','On what date is Twelfth Night traditionally observed when counting Christmas Day as the first day?','5 january|january 5|5th january|january 5th|5/1|5','Count twelve days inclusively from 25 December.'],
 ['hard','If you open one calendar door daily from 1 December to 24 December, how many doors have you opened by the end of 18 December?','18|eighteen','Count inclusively.'],
 ['hard','How many gifts are received in total across all twelve verses of The Twelve Days of Christmas, counting repeats?','364|three hundred and sixty four','Add the triangular numbers from 1 through 12.'],
 ['hard','How many individual gifts are given in the final verse of The Twelve Days of Christmas?','78|seventy eight','Add 1 + 2 + 3 all the way to 12.'],
 ['hard','What are the three gifts named in the traditional nativity story brought by the Magi? Enter them in the conventional order.','gold frankincense myrrh|gold frankincense and myrrh','Gold is first; the other two are aromatic substances.'],
 ['hard','Which language gives us the festive greeting Feliz Navidad?','spanish','It is spoken in Spain and much of Latin America.'],
 ['hard','What is the name of the final ghost to visit Scrooge in A Christmas Carol?','ghost of christmas yet to come|the ghost of christmas yet to come|ghost of christmas future|christmas yet to come|christmas future','It shows him a possible future.'],
 ['hard','Which evergreen tree gives its name to a Christmas carol whose German title is O Tannenbaum?','fir|fir tree|christmas tree|a fir tree','A common type of Christmas tree.'],
 ['hard','What is the name of the festive period from Christmas Day to the traditional eve of Epiphany?','twelve days of christmas|the twelve days of christmas|christmastide','It is also the title of a traditional carol.'],
 ['hard','Complete this festive anagram: T R E H A W (a circular decoration).','wreath','It hangs on a door.'],
 ['hard','A Christmas pudding is cut into eight equal pieces. Four people take one piece, then two more pieces are eaten. What fraction remains?','1/4|one quarter|a quarter|2/8|25%','Two of eight pieces remain.'],
 ['medium','What are the traditional green leaves with prickly edges and bright red berries called?','holly','It is often paired with ivy.'],
 ['easy','What do you hang by a fireplace for small Christmas presents?','stocking|christmas stocking|a stocking','It looks like a large sock.'],
 ['medium','Which Christmas film features an enormous green character who initially dislikes the festivities?','the grinch|grinch|how the grinch stole christmas','His heart famously changes.'],
 ['easy','What do you call a ball-shaped decoration hanging from a Christmas tree?','bauble|a bauble|ornament','It often shines or sparkles.'],
 ['medium','What is the little figure traditionally made from gingerbread called?','gingerbread man|a gingerbread man|gingerbread person','It is shaped like a person.'],
 ['medium','What is the traditional paper crown found inside a Christmas cracker usually made of?','paper|tissue paper','It is thin and easily torn.'],
 ['easy','What animal pulls Santa’s sleigh in the usual Christmas story?','reindeer|a reindeer','It has antlers.'],
 ['hard','A shop has 24 red baubles and 18 gold baubles. What is the red-to-gold ratio in its simplest form?','4:3|4 to 3|4/3','Divide both numbers by six.'],
 ['medium','How many days elapse from 25 December to 1 January?','7|seven','Exactly one week.'],
 ['easy','What is the name of the evening before Christmas Day?','christmas eve','It is 24 December.']
 ];
 rows.forEach(r=>add(...r,'Christmas','Christmas trivia'));
 const general=[
 ['easy','What is the capital of France?','paris','It is home to the Eiffel Tower.'],
 ['easy','How many legs does a spider have?','8|eight','It is not an insect.'],
 ['easy','What planet is known as the Red Planet?','mars','It is the fourth planet from the Sun.'],
 ['easy','What is the largest ocean on Earth?','pacific|pacific ocean|the pacific','It lies between Asia and America.'],
 ['easy','What is the largest land animal?','elephant|african elephant|african bush elephant','It has a trunk.'],
 ['easy','How many players start on the pitch for one football team?','11|eleven','Including the goalkeeper.'],
 ['easy','Which musical instrument typically has 88 black and white keys?','piano|a piano','It has pedals.'],
 ['easy','What is frozen water called?','ice','It melts when warmed.'],
 ['easy','Which animal is known for black and white stripes?','zebra|a zebra','It resembles a horse.'],
 ['easy','Which direction is opposite north?','south','It begins with S.'],
 ['medium','Which planet is the largest in our solar system?','jupiter','It has the Great Red Spot.'],
 ['medium','How many bones are usually counted in an adult human skeleton?','206','Just over two hundred.'],
 ['medium','What is the chemical symbol for gold?','au','From the Latin aurum.'],
 ['medium','What is the capital of Canada?','ottawa','It is not Toronto or Vancouver.'],
 ['medium','Which country is home to the city of Barcelona?','spain','It is in south-west Europe.'],
 ['medium','What is the name of the longest river entirely in the UK?','severn|river severn|the severn','It flows into the Bristol Channel.'],
 ['medium','What is the main language spoken in Brazil?','portuguese','It is also spoken in Portugal.'],
 ['medium','Which instrument does a conductor traditionally hold?','baton|a baton','A small stick.'],
 ['medium','What unit is used to measure electrical resistance?','ohm|ohms','Its symbol is omega.'],
 ['medium','What is the capital of New Zealand?','wellington','It is at the southern end of the North Island.'],
 ['hard','What is the smallest prime number greater than 100?','101','It is divisible only by itself and one.'],
 ['hard','Which chemical element has the symbol Fe?','iron','Its Latin name is ferrum.'],
 ['hard','What is the name of the process by which plants use light to produce sugars?','photosynthesis','It begins with photo.'],
 ['hard','How many degrees are in the interior angles of a pentagon combined?','540|540 degrees','Divide it into three triangles.'],
 ['hard','What is the capital of Iceland?','reykjavik|reykjavík','It starts with R.'],
 ['hard','Which number is the only even prime number?','2|two','All other even numbers are divisible by two.'],
 ['hard','Which SI base unit measures electric current?','ampere|amp|amps|amperes','Its symbol is A.'],
 ['hard','What is the name of the imaginary line at zero degrees longitude?','prime meridian|greenwich meridian|the prime meridian','It runs through Greenwich.'],
 ['hard','How many faces does a regular dodecahedron have?','12|twelve','Each face is a pentagon.'],
 ['hard','Which of the Earth’s layers sits directly beneath its crust?','mantle|the mantle','It is above the core.']
 ];
 general.forEach(r=>add(...r,'General knowledge','General trivia'));
 const wordRows=[
 ['SNOW','WONS','Winter weather'],['FROST','TSORF','Ice crystals on a cold surface'],['GIFT','TFIG','Something given to another person'],['ELVES','SVLEE','Santa’s helpers'],['SLEIGH','HIGELS','Santa’s transport'],['HOLLY','YLOLH','Festive evergreen'],['CANDLE','DLNEAC','A source of light'],['RIBBON','BNIROB','Something used to tie a present'],['STAR','RATS','Something shining overhead'],['REINDEER','DEERREIN','A festive animal'],['TURKEY','KETRUY','Traditional feast bird'],['PUDDING','DGINPUD','A sweet Christmas dish'],['STOCKING','KINGSTOC','A festive item hung by the fireplace'],['GARLAND','DANGARL','A length of festive decoration'],['CRACKER','RAKCREC','Pulled at dinner'],['BAUBLE','BLEBAU','A tree decoration'],['CHIMNEY','NEYCHIM','Santa’s traditional entrance'],['ADVENT','VENTAD','Season before Christmas'],['TINSEL','SILNET','Sparkly decoration'],['MISTLETOE','TOEMISTLE','A festive plant']
 ];
 wordRows.forEach(([a,b,h])=>add(a.length<6?'easy':a.length<8?'medium':'hard','Unscramble '+b+': '+h+'.',a.toLowerCase(),'It begins with '+a[0]+'.','Christmas','Christmas anagram'));
 // Deterministic, pre-built puzzle variations; no runtime AI or network.
 // Preserve the original 40 indices so unfinished hunts remain valid.
 const words=['garden','planet','bridge','castle','rocket','silver','window','forest','puzzle','treasure','rabbit','library','guitar','holiday','cottage','orange','diamond','picture','station','bicycle','kitchen','lantern','penguin','blanket','journey','compass','whistle','rainbow','mountain','waterfall','elephant','sunshine','umbrella','meadow','butterfly','backpack','telescope','keyboard','sandcastle','snowflake'];
 const alpha='ABCDEFGHIJKLMNOPQRSTUVWXYZ';
 for(let i=0;i<40;i++){
  const w=words[i].toUpperCase(),shift=i%3+1;
  const cipher=[...w].map(c=>alpha[(alpha.indexOf(c)+shift)%26]).join('');
  add(i%3===0?'medium':'hard','Decode '+cipher+' by moving each letter '+shift+' place'+(shift===1?'':'s')+' backward in the alphabet.',w.toLowerCase(),'The first letter is '+w[0]+'.','Secret codes','Caesar cipher');
  const nums=[...w].map(c=>alpha.indexOf(c)+1).join('–');
  add(i%3===0?'easy':'medium','Decode '+nums+' using A=1, B=2, … Z=26.',w.toLowerCase(),'The first letter is '+w[0]+'.','Secret codes','Number alphabet');
 }
 for(let i=0;i<40;i++){
  const a=i+3,b=i%8+3,c=i%9+2;
  add('easy','A family has '+a+' gifts and buys '+b+' more. How many gifts do they now have?',String(a+b),'Add '+a+' and '+b+'.','Number puzzles','Addition');
  add('medium','A box contains '+a+' packets with '+b+' chocolates each. How many chocolates are in the box?',String(a*b),'Multiply the number of packets by the chocolates in each.','Number puzzles','Multiplication');
  add('hard','A £'+(20*(i+3))+' item is discounted by '+(5*c)+'%. What is the sale price in pounds?',String(20*(i+3)*(100-5*c)/100),'Subtract '+(5*c)+'% of the original price.','Number puzzles','Discount');
  add('medium','Complete the sequence: '+[a,a+b,a+2*b,a+3*b].join(', ')+', ?',String(a+4*b),'Add '+b+' each time.','Logic','Arithmetic sequence');
  const start=(9*60+i*7)%1440,duration=25+i*3,end=start+duration;
  const time=m=>String(Math.floor(m/60)).padStart(2,'0')+':'+String(m%60).padStart(2,'0');
  add('medium','A journey begins at '+time(start)+' and ends at '+time(end)+'. How many minutes does it take?',String(duration),'Subtract the starting time from the finishing time.','Number puzzles','Elapsed time');
  add('hard','Three consecutive whole numbers add up to '+3*(i+8)+'. What is the largest?',String(i+9),'Divide the total by three to find the middle number.','Logic','Consecutive numbers');
  add('easy','You have '+(3*a+b)+' sweets. You give '+b+' away. How many remain?',String(3*a),'Subtract '+b+' from '+(3*a+b)+'.','Number puzzles','Subtraction');
  add('hard','Find the next number: '+[a,a+c,a+c+(c+2),a+c+(c+2)+(c+4)].join(', ')+', ?',String(a+c+(c+2)+(c+4)+(c+6)),'The differences increase by two each time.','Logic','Growing differences');
  const m=3+i%5,t=5+i%7;
  add('medium','You need '+m+' identical items at £'+t+' each. You pay with £'+(m*t+10+i)+'. How much change do you receive? Enter pounds.',String(10+i),'Calculate the total cost first.','Number puzzles','Change');
  const n=i+9;
  add('hard','What is '+n+' squared minus '+(n-1)+' squared?',String(2*n-1),'Use the difference of two squares, or multiply each number by itself.','Number puzzles','Square difference');
 }
 for(let i=0;i<30;i++){
  const a=i+4,b=2+i%4;
  add('easy','There are '+a+' stockings with '+b+' treats in each. How many treats are there?',String(a*b),'Multiply stockings by treats.','Christmas','Christmas arithmetic');
  add('medium','A Christmas party has '+(a*b)+' mince pies to share equally between '+a+' guests. How many does each guest receive?',String(b),'Divide pies by guests.','Christmas','Christmas sharing');
  add('hard','A shop sells '+a+' boxes of ornaments at £'+(b*4)+' per box. Everything is reduced by 25%. What is the total price in pounds?',String(a*b*3),'Pay three quarters of the original total.','Christmas','Christmas discount');
 }
})();


// v1.9: Stable question indices; only new rounds receive the new format.
window.HuntQuestions=(()=>{
 const bank=window.PUZZLES;
 const manual={
  'rudolph':['Dasher','Comet','Blitzen'], 'mistletoe':['Holly','Ivy','Fir'], 'boxing day':['Christmas Eve','New Year’s Day','Twelfth Night'],
  'turkey':['Duck','Goose','Chicken'], 'reindeer':['Horses','Elk','Donkeys'], 'olaf':['Sven','Kristoff','Hans'],
  'charles dickens':['Jane Austen','Thomas Hardy','Robert Louis Stevenson'], 'ebenezer':['Jacob','Oliver','Arthur'],
  'kevin':['Harry','Buzz','Peter'], 'germany':['France','Italy','Norway'], 'tchaikovsky':['Mozart','Bach','Beethoven'],
  'spanish':['Italian','Portuguese','French'], 'fir':['Oak','Birch','Beech'],
  'paris':['Madrid','Rome','Berlin'], 'mars':['Venus','Jupiter','Mercury'], 'pacific':['Atlantic','Indian','Arctic'],
  'jupiter':['Saturn','Neptune','Earth'], 'ottawa':['Toronto','Vancouver','Montreal'], 'severn':['Thames','Trent','Clyde'],
  'photosynthesis':['Respiration','Fermentation','Germination'], 'reykjavik':['Oslo','Helsinki','Stockholm'],
  'iron':['Lead','Tin','Copper'], 'mantle':['Inner core','Outer core','Atmosphere']
 };
 function hashIndex(i){return ((Math.imul(i+1,2654435761)>>>0)>>>16)}
 function choices(p,i){
  const first=p[2].split('|')[0];
  if(manual[first]&&['Christmas trivia','General trivia'].includes(p[5]))return [first,...manual[first]];
  if(hashIndex(i)%2===0&&/^\d+$/.test(first)&&+first>=2){
   const n=+first,step=Math.max(1,Math.round(n/10));
   const wrong=[n+step,n+2*step,Math.max(0,n-step)];
   return [first,...wrong.map(String)];
  }
  return null;
 }
 const options=bank.map(choices);
 const levels=['easy','medium','hard'];
 const hash=s=>{let x=2166136261;for(const c of String(s))x=Math.imul(x^c.charCodeAt(0),16777619);return x>>>0};
 function shuffle(a,key){a=[...a];let x=hash(key);for(let i=a.length-1;i>0;i--){x=(Math.imul(x,1664525)+1013904223)>>>0;const j=x%(i+1);[a[i],a[j]]=[a[j],a[i]]}return a}
 const buckets={};
 bank.forEach((p,i)=>{const k=[p[0],p[4]==='Christmas'?'festive':'general',options[i]?'choice':'written'].join(':');(buckets[k]??=[]).push(i)});
 function plan({count,per,difficulty,festive=true,key,offsets={},round=1}){
  const routes=Array.from({length:count},()=>[]),next={...offsets};
  // Same difficulty and format slots for every team; the choice slot rotates across levels.
  // One-question games alternate formats by round; larger games always include written questions.
  for(let pos=0;pos<per;pos++){
   const level=difficulty==='mixed'?levels[(pos+round-1)%3]:difficulty;
   const format=(per===1?round%3===0:pos%3===1)?'choice':'written';
   const theme=festive&&(pos+Math.floor(pos/3))%3===0?'festive':'general';
   let k=[level,theme,format].join(':');
   if((buckets[k]?.length||0)<count)k=[level,theme==='festive'?'general':'festive',format].join(':');
   const groups={};for(const i of buckets[k]||[]){const family=bank[i][5]||'Classic riddles';(groups[family]??=[]).push(i)}
   const lists=shuffle(Object.keys(groups),key+'|'+k).map(f=>shuffle(groups[f],key+'|'+k+'|'+f));
   const deck=[];while(lists.some(a=>a.length))for(const a of lists)if(a.length)deck.push(a.shift());
   if(deck.length<count)throw Error('Not enough questions in '+k);
   const start=next[k]||0;
   for(let team=0;team<count;team++){
    const i=deck[(start+team)%deck.length];
    routes[team].push({puzzle:i,choices:format==='choice'?shuffle(options[i],key+'|'+round+'|'+i):null});
   }
   next[k]=start+count;
  }
  return {routes:routes.map((r,t)=>shuffle(r,key+'|'+round+'|team'+t)),next};
 }
 function validOffsets(x){return x&&typeof x==='object'&&!Array.isArray(x)&&Object.keys(x).every(k=>Object.hasOwn(buckets,k)&&Number.isSafeInteger(x[k])&&x[k]>=0&&x[k]<=1e12)}
 const aliases={'rudolph':['rudolf'],'reindeer':['rein deer'],'father christmas':['santa claus','santa','father xmas'],'christmas pudding':['xmas pudding','plum pudding'],'snowman':['snow man'],'bauble':['ornament'],'sleigh':['sled'],'satsuma':['mandarin','clementine']};
 const text=s=>String(s).toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g,'').replace(/[’']/g,'').replace(/[.,!?;"]/g,' ').replace(/[-–—]/g,' ').replace(/\s+/g,' ').trim().replace(/^(the|a|an) /,'').replace(/\bxmas\b/g,'christmas');
 function number(s){
  const raw=String(s).toLowerCase().trim();
  const match=raw.match(/^(?:£\s*)?([+-]?(?:\d+|\d{1,3}(?:,\d{3})+)(?:\.\d+)?)(?:\s*(?:pounds?|minutes?|degrees?))?$/);
  if(match)return Number(match[1].replace(/,/g,''));
  return null;
 }
 function distance(a,b){
  const d=Array.from({length:a.length+1},(_,i)=>[i]);for(let j=0;j<=b.length;j++)d[0][j]=j;
  for(let i=1;i<=a.length;i++)for(let j=1;j<=b.length;j++){d[i][j]=Math.min(d[i-1][j]+1,d[i][j-1]+1,d[i-1][j-1]+(a[i-1]!==b[j-1]));if(i>1&&j>1&&a[i-1]===b[j-2]&&a[i-2]===b[j-1])d[i][j]=Math.min(d[i][j],d[i-2][j-2]+1)}
  return d[a.length][b.length];
 }
 function matches(raw,p){
  if(!String(raw).trim())return false;
  const answers=p[2].split('|'),expanded=answers.flatMap(a=>[a,...(aliases[text(a)]||[])]);
  const numeric=number(raw);
  if(numeric!==null)return expanded.some(a=>number(a)!==null&&number(a)===numeric);
  // Digits, ratios, dates and money must match literally (apart from spacing).
  if(/\d/.test(raw))return expanded.some(a=>/\d/.test(a)&&String(a).toLowerCase().replace(/\s/g,'')===String(raw).toLowerCase().replace(/\s/g,''));
  const input=text(raw);
  if(!input)return false;
  const words=expanded.filter(a=>!/[\d]/.test(a)).map(text);
  if(words.includes(input))return true;
  // Number words, codes and short answers remain exact; no typo guessing on numbers.
  if(answers.some(a=>/\d/.test(a))||/^(decode|unscramble|rearrange|complete this festive anagram|find the next letter)/i.test(p[1]))return false;
  if(!/^[a-z ]+$/.test(input))return false;
  return words.some(a=>{
   if(!/^[a-z ]+$/.test(a))return false;
   const aa=a.replace(/ /g,''),bb=input.replace(/ /g,'');
   if(aa===bb)return true;
   if(aa.length<5||bb.length<5||a.split(' ').length!==input.split(' ').length)return false;
   return distance(aa,bb)<= (aa.length>=9?2:1);
  });
 }
 return {plan,validOffsets,matches,buckets,options};
})();
