'use strict';
const E=require('../classic-engine.js'),a=require('node:assert/strict');
let s=E.grid('four');[0,1,0,1,0,1,0].forEach(i=>a(E.gridMove(s,i)));a.equal(s.winner,1);a(!E.gridMove(s,4));
s=E.grid('four');[0,0,1,1,2,2,3].forEach(i=>a(E.gridMove(s,i)));a.equal(s.winner,1);
s=E.grid('three');[0,3,1,4,2].forEach(i=>a(E.gridMove(s,i)));a.equal(s.winner,1);
s=E.grid('three');[0,1,2,4,3,5,7,6,8].forEach(i=>a(E.gridMove(s,i)));a.equal(s.winner,0);
s=E.squares(1);a(E.squareMove(s,'h',0));a(E.squareMove(s,'v',0));a(E.squareMove(s,'h',1));a(E.squareMove(s,'v',1));a.equal(s.winner,2);a.equal(s.boxes[0],2);
s=E.squares(2);for(const [dir,i] of [['h',0],['v',0],['h',2],['v',1]])a(E.squareMove(s,dir,i));a.equal(s.turn,2,'box completion keeps turn');a(!E.squareMove(s,'v',1));
s=E.draughts();a.equal(E.dMoves(s).length,7);s.board.fill(0);s.board[42]=1;s.board[35]=2;s.board[21]=2;s.board[7]=2;a.equal(E.dMoves(s).length,1);a(!E.dMove(s,42,33));a(E.dMove(s,42,28));a.equal(s.chain,28);a(E.dMove(s,28,14));a.equal(s.board[21],0);a.equal(s.turn,2);
s=E.draughts();s.board.fill(0);s.board[10]=1;s.board[63]=2;a(E.dMove(s,10,1));a.equal(s.board[1],-1);
s=E.chess();a.equal(E.cMoves(s).length,20);a(!E.cMove(s,60,44));const move=(f,t,p)=>a(E.cMove(s,f,t,p),f+' -> '+t);
// Fool's mate
move(53,45);move(12,28);move(54,38);move(3,39);a.equal(s.winner,2);a.equal(s.reason,'Checkmate');
s=E.chess();move(52,36);move(8,16);move(36,28);move(11,27);move(28,19);a.equal(s.board[27],'');a.equal(s.board[19],'P');
s=E.chess();s.board[61]='';s.board[62]='';a(E.cMoves(s).some(m=>m.from===60&&m.to===62));move(60,62);a.equal(s.board[61],'R');a.equal(s.board[62],'K');
s=E.chess();s.board.fill('');s.board[60]='K';s.board[4]='k';s.board[8]='P';s.rights='';move(8,0,'n');a.equal(s.board[0],'N');a.equal(s.winner,0);
s=E.chess();for(let i=0;i<2;i++){move(62,45);move(6,21);move(45,62);move(21,6)}a.equal(s.reason,'Threefold repetition');a.equal(s.winner,0);
s=E.hangman('APPLE');for(const c of 'APLE')a(E.letter(s,c));a.equal(s.winner,1);a(!E.letter(s,'Q'));
s=E.hangman('APPLE');for(const c of 'BCDFGH')a(E.letter(s,c));a.equal(s.winner,2);
console.log('PASS: line wins/draws, box extra turns, compulsory chained draughts captures and kings, chess legal moves/checkmate/castling/en passant/promotion/repetition, hangman');

for(const goal of [4,5,6]){let t=E.grid('four',3,goal);for(let j=0;j<goal;j++){a(E.gridMove(t,0));if(j<goal-1)a(E.gridMove(t,1))}a.equal(t.winner,1);a.equal(t.winning.length,goal);a.equal(t.w,goal+3)}for(const n of [3,4,5,6]){let t=E.grid('three',n,n);for(let j=0;j<n;j++){a(E.gridMove(t,j));if(j<n-1)a(E.gridMove(t,n+j))}a.equal(t.winner,1);a.equal(t.winning.length,n)}for(const n of [2,3,4,5,6]){let t=E.squares(n);for(let i=0;i<t.h.length;i++)a(E.squareMove(t,'h',i));for(let i=0;i<t.v.length;i++)a(E.squareMove(t,'v',i));a.notEqual(t.winner,null);a(t.boxes.every(Boolean))}console.log('PASS: configurable grid and box sizes, 4/5/6-in-row wins');
