const assert=require('node:assert/strict');
const {nodes,allocate,connected,Duel}=require('../rules');
assert.equal(nodes.length,400);
for(const [kind,count] of Object.entries({Minor:320,Notable:60,Keystone:20}))
 assert.equal(nodes.filter(n=>n.type===kind).length,count);
for(const n of nodes)for(const j of n.links)assert(nodes[j].links.includes(n.id));
const ids=new Set();
assert(!allocate(ids,1,60));
for(let i=0;i<20;i++)assert(allocate(ids,i,60));
assert(!allocate(ids,0,60));
assert(allocate(ids,24,60)); // first bridge
assert(!allocate(ids,25,21));
assert(connected(ids));
const spec=(...groups)=>new Set(groups.flatMap(s=>Array.from({length:20},(_,i)=>20*s+i)));
const spawn=(...groups)=>{const d=new Duel(spec(...groups));d.y=d.x+100;return d};
function run(d,n,move=0){while(n-->0)d.step(move);return d}
function act(d,name,n,move=0){d.push(name);return run(d,n,move)}
let d=spawn();act(d,'light',6);assert.equal(d.foe,320);run(d,1);assert.equal(d.foe,302);
run(d,7);act(d,'light',14);assert.equal(d.foe,284); // buffered
d=spawn();run(d,40);assert.equal(d.hp,55);
d=spawn();run(d,34);act(d,'roll',6);assert.equal(d.hp,100);
d=spawn();run(d,39);act(d,'roll',1);assert.equal(d.hp,55);
d=spawn();d.sp=0;act(d,'heavy',5);assert(!d.action);
d=spawn();act(d,'cast',38);act(d,'cast',1);assert.equal(d.foe,260);assert(!d.action);
d=spawn(0);d.hp=5;run(d,40);assert.equal(d.hp,30);run(d,120);assert.equal(d.hp,0);
assert.equal(run(spawn(1),40).foe,285);
d=spawn(2);d.hp=70;act(d,'heavy',22);assert.equal(d.hp,82);run(d,26);act(d,'heal',1);assert(!d.action);
d=spawn(3);d.hp=25;act(d,'light',7);assert.equal(d.foe,320-d.b.light*2);
d=spawn(4);act(d,'roll',18);assert.equal(d.sp,100);assert(Math.abs(d.x-337.5)<.01);
assert.equal(act(spawn(5),'roll',18).foe,298);
d=spawn(6);act(d,'light',7);act(d,'roll',1);assert.equal(d.action,'roll');
assert(act(spawn(7),'roll',20).inv>0);
d=spawn(8);run(d,30);act(d,'heavy',10);assert(d.hp>85);
d=spawn(9);act(d,'heavy',22);assert.equal(d.wind,0);
d=spawn(10);d.y=710;act(d,'heavy',36);assert(d.foe<320);
d=spawn(11);act(d,'light',15);assert.equal(d.foe,320-2*Math.round(d.b.light*.65));
d=spawn(12);d.blood=0;act(d,'cast',1);assert.equal(d.hp,78);
d=spawn(13);act(d,'cast',12);assert(d.freeze&&d.foe===320);
d=spawn(14);d.hp=6;act(d,'cast',12);assert.equal(d.hp,61);
d=spawn(15);run(d,34);act(d,'roll',6);assert.equal(d.foe,282);
d=spawn(16);act(d,'light',7);assert.equal(d.hp,1);assert.equal(d.foe,266);
d=spawn(17);d.hp=30;d.sp=5;act(d,'heal',25);assert(d.inv&&d.sp===100);
d=spawn(18);d.y=990;act(d,'cast',12);assert(d.gap===78);
d=spawn(19);assert(d.blood===3&&!d.flasks);
console.log('PASS · topology, budget, timing, blood and all 20 keystones');
d=spawn();d.freeze=200;
act(d,'throw',7);assert(!d.blade);
run(d,9);assert(d.blade);assert.equal(d.foe,306);
act(d,'light',2);assert(!d.action);
act(d,'roll',30,-1);assert(d.blade.back);assert(d.x<200);
run(d,30);assert(!d.blade);assert.equal(d.foe,283);
d=spawn();d.freeze=100;d.x=1200;d.y=1220;
act(d,'throw',25);assert(!d.blade);assert.equal(d.foe,283);
console.log('PASS · outbound, melee lockout, moving catch, two-hit cap, wall reversal');
