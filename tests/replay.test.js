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
