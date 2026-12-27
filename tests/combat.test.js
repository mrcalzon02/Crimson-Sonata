'use strict';
const assert=require('node:assert/strict');
const {Duel}=require('../rules');
const post=()=>new Duel([],false,true);
const advance=(d,n,move=0)=>{for(let i=0;i<n;i++)d.step(move)};
const events=(d,type)=>d.events.filter(e=>e.type===type);

// Input on the last valid buffer boundary starts on the frame after recovery.
for(const press of [12,13]){
 const d=post();
 assert.equal(d.ticks,0);
 d.push('light');advance(d,press);
 d.push('heavy');advance(d,44-press);
 assert.deepEqual(d.events[0],{tick:0,type:'input',action:'light'});
 assert.deepEqual(d.events[1],{tick:1,type:'pose',action:'light',inputTick:0,latency:1});
 if(press===13){
  assert.deepEqual(events(d,'pose')[1],{tick:22,type:'pose',action:'heavy',inputTick:13,latency:9});
  assert.equal(d.action,'heavy');
 }else{
  assert.equal(events(d,'expired')[0].tick,22);
  assert.equal(events(d,'pose').length,1);
  assert.equal(d.action,'');
 }
}
{
 const d=post();
 d.push('light');d.push('throw');advance(d,16);
 assert.equal(events(d,'replaced')[0].action,'light');
 assert.equal(events(d,'release')[0].tick,8);
 d.push('roll');advance(d,27,1);
 assert.deepEqual(events(d,'hit').map(e=>[e.tick,e.action,e.damage]),[[24,'outbound',14],[37,'return',23]]);
 assert.deepEqual(events(d,'catch'),[{tick:43,type:'catch',action:'throw',during:'roll'}]);
 assert.equal(d.blade,null);
 assert.equal(d.totalDamage,37);
}
for(const [x,y] of [[1200,1220],[80,60]]){
 const d=post();
 d.x=x;d.y=y;
 d.push('throw');advance(d,16);
 assert.equal(events(d,'turn')[0].reason,'wall');
 assert.equal(events(d,'catch').length,1);
 assert.deepEqual(events(d,'hit').map(e=>e.action),['outbound','return']);
 assert.equal(d.totalDamage,37);
}
console.log('PASS · nine-tick buffer, replaced input, wall reversals and catch during dodge');

{
 // Cross the target, then cut back toward it. Neither attacks nor time kill the post.
 const d=post(),target=d.y;
 advance(d,61,1);assert(d.x>target);
 for(let i=0;i<120;i++){
  d.push('light');advance(d,60);
  assert.equal(d.dir,-1);
  assert.equal(d.y,target);
 }
 assert.equal(d.totalDamage,120*18);
 assert.equal(d.foe,320);
 assert.equal(d.hp,100);
 assert(!d.done&&!d.wind&&!d.count);
 assert.equal(d.events.length,256);
 assert(d.events.every(Object.isFrozen));
 assert.equal(d.events.at(-1).tick,61+119*60+7);
}
{
 const tide=Array.from({length:20},(_,i)=>360+i);
 const d=new Duel(tide,false,true),target=d.y;
 d.push('cast');advance(d,12);
 assert.equal(d.y,target);
 assert.equal(d.totalDamage,d.b.spell);
}
{
 const d=new Duel([]);
 d.foe=5;d.y=d.x+100;
 d.push('light');advance(d,50);
 assert.equal(d.ticks,7);
 assert.equal(d.totalDamage,5);
 assert.equal(events(d,'hit')[0].damage,5);
}
console.log('PASS · facing after crossing, immortal stationary target, trace retention and overkill');

for(const press of [15,16]){
 // Hook lands on tick 40. Tick 25 of the flask resolves before a simultaneous hit.
 const d=new Duel([]);
 d.y=d.x+100;d.hp=75;
 advance(d,press);d.push('heal');advance(d,40-press);
 assert.equal(d.flasks,1);
 assert.deepEqual(events(d,'wound'),[{tick:40,type:'wound',action:'HOOK',damage:45}]);
 if(press===15){
  assert.equal(d.hp,55);
  assert.deepEqual(events(d,'heal'),[{tick:40,type:'heal',action:'heal',amount:25}]);
  assert.equal(events(d,'interrupt').length,0);
  assert.equal(d.action,'heal');
 }else{
  assert.deepEqual(events(d,'interrupt'),[{tick:40,type:'interrupt',action:'heal'}]);
  assert.equal(d.action,'');
  d.push('light');advance(d,1);
  assert.equal(d.action,'light');
  advance(d,30);
  assert.equal(d.hp,30);
  assert.equal(d.flasks,1);
  assert.equal(events(d,'heal').length,0);
 }
}
console.log('PASS · flask interruption, debit, immediate control and same-tick resolution');
