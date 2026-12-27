'use strict';
const assert=require('node:assert/strict');
const {Duel}=require('../rules.js');
const {HuntReplay}=require('../replay.js');

const tape=new HuntReplay();
assert.equal(tape.start(),false);
assert.equal(tape.step(),false);
assert.equal(tape.current(),null);
assert.equal(tape.progress,0);

const duel=new Duel(new Set([219]));
duel.push('throw');
for(let i=0;i<8;i++)duel.step();
const bladeX=duel.blade.x;
duel.pattern={name:'HOOK',rest:45};
duel.events=[{type:'pose',action:'throw',tick:1,latency:1}];
duel.ticks=8;
duel.training=true;
duel.totalDamage=23;
tape.record(duel,95,1.5,true);
duel.step();
duel.pattern.rest=0;
duel.b.keys.clear();
duel.b.reach=1;
duel.foe=130;
duel.events.push({type:'hit',action:'outbound',tick:9,damage:14});

assert(tape.start());
assert.equal(tape.start(),false);
const frame=tape.current(),view=frame.d;
assert.deepEqual([frame.clock,frame.walk,frame.moving],[95,1.5,true]);
assert.deepEqual([view.phase,view.b.reach,view.has(10),view.pattern.rest],[1,146,true,45]);
assert.deepEqual([view.training,view.ticks,view.totalDamage],[true,8,23]);
assert.equal(view.events.length,1);
assert.equal(view.blade.x,bladeX);
assert.notEqual(duel.blade.x,bladeX);
for(const item of [frame,view,view.b,view.b.keys,view.blade,view.pattern,view.events,view.events[0]]){
 assert(Object.isFrozen(item));
}
assert.throws(()=>{view.blade.x=0},TypeError);
assert.equal(view.step,undefined);
assert.equal(tape.progress,1);
tape.record(duel,96,2,true); // live writes during playback are ignored
for(let i=0;i<3;i++)assert(tape.step());
assert.equal(tape.step(),false);
assert.equal(tape.current(),null);
assert.equal(tape.playing,false);
assert(tape.start());
assert.equal(tape.current(),frame);
tape.stop();

// Wrap twice and replace entries in a capped event queue. Each picture
// must keep the history available on that tick, even after future hits.
const long=new HuntReplay(),d=new Duel(new Set());
d.events=[];
for(let i=1;i<=800;i++){
 d.events.push({type:'hit',tick:i});
 if(d.events.length>8)d.events.shift();
 d.ticks=i;
 long.record(d,i,0,false);
}
const live=JSON.stringify(d);
assert(long.start());
let count=0;
do{
 const tick=441+Math.floor(count/4);
 const snap=long.current();
 assert.equal(snap.clock,tick);
 assert.equal(snap.d.events.at(-1).tick,tick);
 assert.equal(long.progress,(tick-441)/359);
 count++;
}while(long.step());
assert.equal(count,1440);
assert.equal(JSON.stringify(d),live);
assert(long.start());
assert.equal(long.current().clock,441);
long.stop();
long.record(d,801,0,false);
assert(long.start());
assert.equal(long.current().clock,442);
// Replay an actual moving catch, then resume against a control duel.
const a=new Duel(new Set()),b=new Duel(new Set()),throwTape=new HuntReplay();
a.push('throw');
b.push('throw');
const blades=[];
for(let i=0;i<60;i++){
 a.step(1);
 b.step(1);
 throwTape.record(a,i,i*.23,true);
 blades.push(a.blade&&{...a.blade});
}
assert(blades.some(z=>z&&!z.back)&&blades.some(z=>z&&z.back)&&!blades.at(-1));
assert(throwTape.start());
for(const blade of blades){
 assert.deepEqual(throwTape.current().d.blade,blade);
 for(let i=0;i<4;i++)throwTape.step();
}
assert.equal(throwTape.playing,false);
a.push('heavy');
b.push('heavy');
for(let i=0;i<100;i++){a.step(1);b.step(1)}
assert.deepEqual(a,b);
console.log('PASS · immutable replay, capped trace, circular history, quarter speed, cancel, resume');

// Build a short timeline containing a persistent cue and a duplicate record.
// Tick one will fall out of history while its lingering cue is still visible.
const review=new HuntReplay(),actor=new Duel(new Set());
assert.equal(review.length,0);
assert.equal(review.index,0);
assert.deepEqual(review.impacts,[]);
assert.equal(review.togglePause(),false);
assert.equal(review.seek(1),false);
assert.equal(review.paused,false);
actor.attackDir=-1;
actor.impactCue=null;
for(let tick=1;tick<=360;tick++){
 actor.ticks=tick;
 if(tick===4){
  actor.attackDir=1;
  actor.trace('windup','CRUSH',{dir:1});
 }
 if([1,7,22,360].includes(tick)){
  const action=tick===7?'CRUSH':'HOOK';
  const outcome=tick===7?'miss':tick===22?'evade':'wound';
  actor.impactCue={tick,dir:actor.attackDir,origin:actor.y,range:tick===7?218:166,action,outcome};
  actor.trace(outcome,action,outcome==='miss'?{reason:'behind'}:{});
 }
 if(tick===8)actor.y=actor.x+78; // Undertow displaces the enemy after impact.
 review.record(actor,tick,0,false);
 if(tick===22)review.record(actor,tick,0,false);
}
actor.impactCue.outcome='miss';
assert.equal(review.length,360);
assert(review.start());
assert.deepEqual(review.impacts,[
 {index:5,outcome:'miss'},{index:20,outcome:'evade'},{index:359,outcome:'wound'}
]);
assert(Object.isFrozen(review.impacts)&&review.impacts.every(Object.isFrozen));
assert.equal(review.current().d.attackDir,-1);
assert(review.step());
assert(review.togglePause());
const frozen=review.current();
for(let i=0;i<100;i++)assert(review.step());
assert.equal(review.current(),frozen);
assert.equal(review.index,0);
assert.equal(review.togglePause(),false);
assert(review.step());assert(review.step());assert(review.step());
assert.equal(review.index,1); // ordinary pause retains subframe position
assert(review.seek(4));
assert(review.paused&&review.playing);
assert.equal(review.index,5);
const miss=review.current().d;
assert.equal(miss.attackDir,1);
assert.equal(miss.events.at(-2).dir,1);
assert.equal(miss.events.at(-1).reason,'behind');
assert.deepEqual(miss.impactCue,{tick:7,dir:1,origin:920,range:218,action:'CRUSH',outcome:'miss'});
assert.throws(()=>{miss.impactCue.dir=-1},TypeError);
assert(review.seek(1));
assert.notEqual(review.current().d.y,miss.y);
assert.equal(review.current().d.impactCue.origin,miss.y);
assert(review.seek(-2));
assert.equal(review.current().d.ticks,6);
assert(review.seek(1));
assert.equal(review.current().d,miss);
assert.equal(review.seek(NaN),false);
assert.equal(review.seek(0.5),false);
assert.equal(review.current().d,miss);
assert(review.seek(-1000));
assert.equal(review.index,0);
assert.equal(review.progress,0);
assert(review.seek(1000));
assert.equal(review.index,359);
assert.equal(review.progress,1);
assert.equal(review.current().d.impactCue.outcome,'wound');
assert.equal(review.togglePause(),false);
for(let i=0;i<3;i++)assert(review.step());
assert.equal(review.step(),false);
assert.equal(review.index,0);
assert.equal(review.paused,false);
assert(review.start());
assert(review.seek(1));
review.stop();
assert(!review.paused&&!review.playing);
actor.ticks=361;
review.record(actor,361,0,false);
assert(review.start());
assert(!review.paused);
assert.deepEqual(review.impacts,[
 {index:4,outcome:'miss'},{index:19,outcome:'evade'},{index:358,outcome:'wound'}
]);

// Review a live attack, then compare subsequent combat with a control.
const fight=new Duel(new Set()),control=new Duel(new Set()),battleTape=new HuntReplay();
for(let i=0;i<300&&!fight.flash;i++){
 fight.step();control.step();
 battleTape.record(fight,i,0,false);
}
assert(fight.flash>0);
assert(battleTape.start());
assert(battleTape.seek(battleTape.length-1));
assert.equal(battleTape.current().d.hp,fight.hp);
assert.deepEqual(battleTape.current().d.impactCue,fight.impactCue);
for(let i=0;i<120;i++)assert(battleTape.step());
assert(battleTape.seek(-1));
assert.equal(battleTape.current().d.hp,fight.b.health);
battleTape.stop();
fight.push('light');control.push('light');
for(let i=0;i<60;i++){fight.step();control.step()}
assert.deepEqual(fight,control);
console.log('PASS · directional cues, impact markers, pause and seek across wrap, live continuity');
