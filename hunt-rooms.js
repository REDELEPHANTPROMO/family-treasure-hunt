window.HuntRooms={
'Lounge':[['Behind a cushion','Where you sink into softness after a long day, look behind the comfort.'],['Under a coffee table','Where cups might rest, look below the low tabletop.'],['Beside the television','Find the screen that brings you stories without opening a book.'],['Behind a curtain','I keep the daylight out and hang in folds. Look behind me.']],
'Kitchen':[['On the fridge','I keep your milk cool and hum quietly. Look on my outside.'],['Beside the kettle','I whistle or click when it is time for tea. Search beside me.'],['Under the table','Where meals are shared, look beneath the tabletop.'],['Inside an empty cupboard','A little door with empty shelves conceals your next clue.']],
'Dining room':[['Under a chair','Find a seat at the table and look beneath it.'],['Under the table','Where dinner is served, look beneath the tabletop.'],['On the sideboard','I stand against the wall, a home for plates and odds and ends.']],
'Bedroom 1':[['Under a pillow','A soft place for sleepy heads conceals a secret.'],['On the bedside table','Find the little table that waits beside the bed.'],['Behind a curtain','Find the fabric guarding the window; look behind it.']],
'Bedroom 2':[['Under a pillow','A soft place for sleepy heads conceals a secret.'],['On the bedside table','Find the little table that waits beside the bed.'],['Behind a curtain','Find the fabric guarding the window; look behind it.']],
'Bedroom 3':[['Under a pillow','A soft place for sleepy heads conceals a secret.'],['On the bedside table','Find the little table that waits beside the bed.'],['Behind a curtain','Find the fabric guarding the window; look behind it.']],
'Main bathroom':[['Beside the mirror','I show you a familiar face every morning. Look beside me.'],['On a dry shelf','Look where small things can sit safely, away from the water.']],
'Hall':[['Beside the coat rack','Outside clothes wait here when you come home. Look beside them.'],['On a shelf','Where little things rest in the passage, look on a shelf.']],
'Landing':[['On a shelf','At the top of the stairs, seek the place where little things rest.'],['Beside a picture frame','A moment frozen in time hangs or stands nearby. Search beside it.']],
'Study':[['Under the desk','Where work happens, look beneath the writing surface.'],['Beside the computer','The machine that connects you to the world has a secret nearby.'],['On a bookshelf','A forest of stories stands in rows. Seek a secret among them.']],
'Utility room':[['On a clear dry shelf','Find a dry, reachable shelf where everyday household things are kept.'],['Beside an empty laundry basket','Where clothes wait for their turn to be washed, look beside the basket.'],['Beside the door frame','Look beside the doorway, away from appliances and supplies.']],
'Boiler room':[['Outside the door','Find the doorway to the room that helps keep the house warm. Look outside it; do not enter.']],
'Snug':[['Behind a cushion','In the cosy room, look behind the soft place to rest.'],['Under a side table','Find the small table beside a comfortable seat; look beneath it.'],['On a reachable bookshelf','Look where stories are lined up in rows.']],
'En-suite bathroom':[['Beside the mirror','In the bathroom attached to a bedroom, look beside the familiar reflection.'],['On a dry, reachable shelf','Find a shelf away from taps and water.']]

};
// Room-level versions of the same Treasure Hunt clues (omit hiding-place directions).
window.HuntRoomRiddles={
 'Lounge':['Where you sink into softness after a long day.','Where a screen brings you stories without opening a book.'],
 'Kitchen':['Where milk is kept cool and something hums quietly.','Where something whistles or clicks when it is time for tea.'],
 'Dining room':['Where dinner is served and seats gather around a table.','Where plates and odds and ends find a home on a sideboard.'],
 'Bedroom 1':['A room with a soft place for sleepy heads and a little table beside the bed.'],
 'Bedroom 2':['A room with a soft place for sleepy heads and a little table beside the bed.'],
 'Bedroom 3':['A room with a soft place for sleepy heads and a little table beside the bed.'],
 'Main bathroom':['Where a mirror shows you a familiar face every morning.'],
 'Hall':['Where outside clothes wait when you come home.'],
 'Landing':['At the top of the stairs, where the passage leads to other rooms.'],
 'Study':['Where work happens at a writing surface.','Where the machine that connects you to the world stands near a forest of stories.'],
 'Utility room':['Where clothes wait for their turn to be washed.'],
 'Boiler room':['Outside the doorway to the room that helps keep the house warm. Do not enter.'],
 'Snug':['The cosy room with a soft place to rest.'],
 'En-suite bathroom':['Where a familiar reflection awaits, just beyond a place for sleepy heads.']
};

// Photo Hunt room riddles (the existing Treasure Hunt clues remain unchanged).
(()=>{
 const extra={
 'Lounge':['Where the sofa is waiting for company','Where evening programmes come to life','Where people relax after supper','Where cushions are rarely far away','Where the family gathers to watch a film','Where a comfortable chair invites you to sit','Where a remote control often goes missing','Where guests might be invited to sit','Where a coffee table may stand before a sofa','Where you put your feet up after a busy day'],
 'Kitchen':['Where tomorrow’s breakfast is prepared','Where pans and plates have their home','Where a cook measures and mixes','Where food goes from raw to cooked','Where a fridge keeps things fresh','Where a kettle makes a cup of tea possible','Where you wash the dishes','Where chopping boards earn their keep','Where delicious smells often begin','Where recipes become meals'],
 'Dining room':['Where the family shares a meal','Where chairs surround a table','Where dinner guests take their seats','Where placemats wait for plates','Where people pass the salt','Where a meal becomes a gathering','Where knives and forks meet','Where you might lay the table','Where conversation accompanies supper','Where a chair is pulled out for dinner'],
 'Bedroom':['Where dreams begin at night','Where the day ends under a blanket','Where pillows wait for sleepy heads','Where an alarm may wake you','Where a duvet keeps you warm','Where you rest after a long day','Where a bedside lamp might glow','Where pyjamas belong at bedtime','Where a mattress supports a sleeping person','Where you might make the bed each morning'],
 'Bathroom':['Where you brush your teeth','Where soap helps wash your hands','Where a towel dries wet hands','Where a mirror meets your morning face','Where taps supply water','Where you wash away the day','Where a toothbrush might live','Where a basin catches water','Where you freshen up before going out','Where shampoo may be kept'],
 'Hall':['Where visitors first arrive','Where shoes may wait by the door','Where coats are put on before leaving','Where the entrance leads inside','Where you greet someone at the door','Where a doormat catches the mud','Where outdoor clothing often waits','Where you pass on your way out','Where the front door is nearby','Where the journey through the house begins'],
 'Landing':['Where the stairs reach the upper floor','Where upstairs doors may meet','Where you arrive after climbing upstairs','Where the upper passage connects rooms','Where the staircase ends','Where a bannister may run alongside','Where the first floor opens out','Where you choose which upstairs room to enter','Where you pass between upstairs rooms','Where the top step is near'],
 'Study':['Where quiet work gets done','Where a pen and notebook may meet','Where a desk waits for its owner','Where a computer may help with work','Where books offer answers','Where concentration is welcome','Where paperwork might be sorted','Where ideas are written down','Where a chair faces a desk','Where a task can be finished in peace'],
 'Utility room':['Where laundry waits its turn','Where clean clothes might be folded','Where everyday household chores happen','Where washing day begins','Where a laundry basket may stand','Where household tasks are organised','Where fabrics are made fresh','Where clothes may be sorted','Where chores happen away from the kitchen','Where washing and drying may take place'],
 'Boiler room':['Find the closed doorway near the heating system — stay outside','Look outside the room that keeps the house warm','Find the outside of the heating room door','Where warmth starts, stop at the doorway','Find the door to the heating equipment; do not enter','Outside the place that supplies household heat','Seek the doorway to the house’s warmth','Stay outside the room responsible for warm radiators','Go only to the exterior of the heating room','Find the doorway to the room that helps heat the home'],
 'Snug':['Where a little quiet is welcome','Where a cosy chair might be waiting','Where you might curl up with a book','Where the house feels especially cosy','Where a small retreat offers peace','Where a soft seat invites a pause','Where a quiet conversation feels at home','Where you might take a break alone','Where a comfortable corner offers rest','Where a smaller sitting room may be found'],
 'Garden':['Where plants reach for the sky','Where fresh air surrounds you','Where flowers may bloom','Where a green space welcomes sunshine','Where birds may visit','Where the seasons change in view','Where soil helps things grow','Where you step outside for a breath of air','Where leaves rustle in the breeze','Where a gardener might spend an afternoon']
 };
 for(const room of [...Object.keys(window.HuntRoomRiddles),'Garden']){
 const key=room.startsWith('Bedroom')?'Bedroom':room.toLowerCase().includes('bathroom')?'Bathroom':room;
 const list=(extra[key]||[]).map(t=>room==='En-suite bathroom'?t+' beside a bedroom':t);
 window.HuntRoomRiddles[room]=[...new Set([...(window.HuntRoomRiddles[room]||[]),...list])];
 }
})();
