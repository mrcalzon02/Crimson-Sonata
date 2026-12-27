'use strict';
const assert=require('node:assert/strict');
const {Duel}=require('../rules');
function run(d,n,move=0){for(let i=0;i<n;i++)d.step(move)}
function spawn(side,...schools){
 const ids=schools.flatMap(s=>Array.from({length:20},(_,i)=>s*20+i));
 const d=new Duel(ids);
 d.y=640;d.x=d.y+side*100;
 return d;
}
const events=(d,type)=>d.events.filter(e=>e.type===type);

for(const side of [-1,1]){
 const d=spawn(side,4); // Fractional movement from Silk bonuses.
 run(d,30,-side);
 assert.equal(d.x,d.y+side*60);
 d.step(side);
 assert(d.gap>60);
 const short=spawn(side,4);
 short.push('roll');run(short,29,-side);
 assert.equal(short.x,short.y+side*60,'short roll should land on original side');

 // Cornered Hunter cannot be forced through the enemy, but can roll out.
 const corner=spawn(side);
 corner.x=side===1?1225:55;corner.y=corner.x-side*60;
 run(corner,6,side);run(corner,6,-side);
 assert.equal(corner.x,corner.y+side*60);
 corner.push('roll');run(corner,29,-side);
 assert(Math.abs(corner.x-(corner.y-side*115))<1e-9);

 // The far wall needs enough room for the Hunter's body to land.
 for(const space of [0,59,60]){
  const wall=spawn(side,5);
  wall.y=(side===1?55:1225)+side*space;
  wall.x=wall.y+side*100;
  wall.push('roll');run(wall,29,-side);
  assert.equal(wall.x,wall.y+side*(space===60?-60:60));
  assert.equal(wall.totalDamage,space===60?22:0);
 }
}
console.log('PASS · solid approach, short roll recovery, corner escape and wall landing limits');

for(const side of [-1,1]){
 const d=spawn(side,5,15);
 d.step();
 assert.deepEqual(d.events[0],{type:'windup',action:'HOOK',tick:1,dir:side});
 d.push('roll');run(d,29,-side);
 assert.equal(d.attackDir,side);
 assert.equal(d.totalDamage,22);
 assert((d.x-d.y)*side<0&&d.gap<=166);
 run(d,10);
 assert.equal(d.hp,100);assert.equal(d.totalDamage,22);
 assert.deepEqual(events(d,'miss'),[{type:'miss',action:'HOOK',tick:40,reason:'behind'}]);
 assert(Object.isFrozen(d.impactCue));
 assert.deepEqual(d.impactCue,{tick:40,origin:640,dir:side,range:166,action:'HOOK',outcome:'miss'});
 run(d,45);assert.equal(d.attackDir,side);
 d.step();assert.equal(d.attackDir,-side);
 assert.equal(d.pattern.name,'CRUSH');assert.equal(d.impactCue,null);

 // Being behind takes priority over evasion. Mirror only counters actual threats.
 for(const press of [28,34]){
  const m=spawn(side,15);run(m,press);
  m.push('roll');run(m,40-press,-side);
  assert(m.inv>0);
  assert.equal(m.impactCue.outcome,press===28?'miss':'evade');
  assert.equal(m.totalDamage,press===28?0:38);
 }
}
console.log('PASS · facing lock, renewed aim, Passing Cut and Mirror on both sides');

// Each pattern reaches its outermost point, with unchanged timing and damage.
// The nearest point beyond is a miss even before considering invulnerability.
for(const [action,wind,range,damage,rest] of [
 ['HOOK',39,166,45,45],['CRUSH',67,218,70,62],['BACKLASH',28,187,39,29]
]){
 for(const side of [-1,1])for(const offset of [0,0.01]){
  const d=spawn(side);
  if(action==='CRUSH')d.count=1;
  if(action==='BACKLASH')d.foe=160;
  d.step();d.x=d.y+side*(range+offset);
  run(d,wind-1);
  assert.equal(d.impactCue,null);
  assert.equal(d.hp,100);
  d.step();
  assert.equal(d.hp,offset?100:100-damage);
  assert.equal(d.wait,rest);
  assert.deepEqual(d.impactCue,{tick:wind+1,origin:640,dir:side,range,action,outcome:offset?'miss':'wound'});
  if(offset)assert.equal(events(d,'miss')[0].reason,'range');
 }
}
{
 const d=spawn(-1,9);
 d.step();d.push('heavy');run(d,39);
 assert.equal(d.wind,0);assert(d.wait>0);
 assert.equal(d.hp,100);assert.equal(d.impactCue,null);
 assert.equal(events(d,'miss').length,0);
}
{
 const d=spawn(-1,18);
 run(d,40);const strike=d.impactCue;
 d.push('cast');run(d,12);
 assert.equal(d.gap,78);assert.notEqual(d.y,640);
 assert.equal(d.impactCue,strike);assert.equal(d.impactCue.origin,640);
}
console.log('PASS · all pattern boundaries, recovery, interrupt and fixed impact origin');
