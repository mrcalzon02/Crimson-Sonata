'use strict';
// Deterministic 60 Hz duel. Rendering and wall time never decide a hit.
const paths = [
 ['Vessel','Second Pulse','Once per hunt, survive a fatal blow with 30 health.', 'health',3],
 ['Thorn','Briar Crown','Reflect 35 damage on each unguarded wound.', 'armor',1],
 ['Reap','Red Dividend','Heavy hits restore 12 health. Flasks stop working.', 'heavy',2],
 ['Fervor','Last Light','Double scythe damage below 35% health.', 'light',1],
 ['Silk','Slipstream','Dodging costs no stamina. Halve dodge travel.', 'speed',0.08],
 ['Fang','Passing Cut','Deal 22 when a dodge crosses the enemy.', 'travel',2],
 ['Thread','Seam Ripper','Cancel an attack into dodge after impact.', 'recovery',0.65],
 ['Wake','Ghost Step','Gain 8 invulnerable frames but dodging costs 12 more.', 'stamina',2],
 ['Steel','Black Anchor','Heavy windup reduces incoming damage by 75%.', 'armor',1],
 ['Bell','Toll','Heavy hits interrupt a windup once per enemy phase.', 'heavy',2],
 ['Orbit','Long Eclipse','Triple heavy reach. Add 14 frames of windup.', 'reach',2],
 ['Flurry','Whirlwind','Light cuts strike twice for 65% each, 8 frames apart.', 'light',1],
 ['Hunger','Open Vein','Cast with 22 health when blood is empty. Cannot kill you.', 'spell',2],
 ['Choir','Still Choir','Casting freezes the enemy for 80 frames instead of hurting it.', 'stamina',2],
 ['Suture','Transfusion','Casting heals 55 instead of dealing damage.', 'healing',2],
 ['Mirror','Return Stroke','Evading a hit automatically counters for 38.', 'recovery',0.65],
 ['Vow','Glass Saint','Cap health at 1. Triple all direct attack damage.', 'speed',0.08],
 ['Hearth','Last Refuge','Flasks replenish all stamina and grant 45 frames of safety.', 'healing',2],
 ['Tide','Undertow','Casting pulls the target into melee and deals damage.', 'spell',2],
 ['Dawn','Sunless','Start each hunt with two extra blood charges but no flasks.', 'reach',2]
];
const nodes = paths.flatMap(([school,title,desc,stat,value],s)=>
 Array.from({length:20},(_,i)=>{
  const depth=i+1, id=s*20+i, key=depth===20, big=depth%5===0;
  const amount=+(value*(big?3:1)).toFixed(2);
  const links=[];
  if(i) links.push(id-1);
  if(!key) links.push(id+1);
  if(big&&!key) links.push((id+20)%400,(id+380)%400);
  return {id,s,depth,school,links,stat,amount:key?0:amount,
   type:key?'Keystone':big?'Notable':'Minor',
   title:key?title:school+' '+depth,
   desc:key?desc:'+'+amount+' '+({recovery:'stamina / second',speed:'speed per tick',travel:'dodge distance',reach:'scythe range',armor:'% damage reduction',spell:'cast damage',healing:'flask healing',heavy:'heavy damage',light:'light damage',health:'health',stamina:'stamina'})[stat]};
 }));
function connected(ids) {
 const seen=new Set(), queue=Array.from(ids).filter(id=>nodes[id]?.depth===1);
 while(queue.length){
  const id=queue.pop();
  if(seen.has(id)) continue;
  seen.add(id);
  for(const n of nodes[id].links) if(ids.has(n)) queue.push(n);
 }
 return seen.size===ids.size;
}
function allocate(ids,id,budget){
 if(!nodes[id])return false;
 const next=new Set(ids);
 if(next.has(id))next.delete(id);else next.add(id);
 if(next.size>budget||!connected(next))return false;
 ids.clear();next.forEach(n=>ids.add(n));return true;
}
function build(ids){
 const b={health:100,stamina:100,recovery:38,light:18,heavy:39,spell:60,
  healing:45,speed:5,travel:175,reach:146,armor:0,keys:new Set()};
 for(const id of ids){
  const n=nodes[id];
  if(n.depth===20)b.keys.add(n.s);else b[n.stat]+=n.amount;
 }
 b.armor=Math.min(50,b.armor);
 if(b.keys.has(16))b.health=1;
 return b;
}
const attacks={throw:[8,16,28],light:[7,21,16],heavy:[22,48,31],roll:[0,29,24],cast:[12,38,0],heal:[25,52,0]};
const arenaLeft=55, arenaRight=1225, bodyGap=60;
const patterns=[
 {name:'HOOK',wind:39,range:166,damage:45,rest:45},
 {name:'CRUSH',wind:67,range:218,damage:70,rest:62},
 {name:'BACKLASH',wind:28,range:187,damage:39,rest:29}
];
class Duel{
 constructor(ids,sharpened=false,training=false){
  this.training=training;this.ticks=0;this.events=[];this.totalDamage=0;
  this.b=build(ids);this.x=250;this.y=training?550:920;this.hp=this.b.health;this.sp=this.b.stamina;
  this.foe=320;this.blood=this.has(19)?3:1;this.flasks=this.has(19)?0:2;
  this.t=0;this.dir=1;this.blade=null;this.inv=0;this.flash=0;this.hit=0;
  this.attackDir=-1;this.impactCue=null;
  this.count=0;this.wait=0;this.wind=0;this.freeze=0;this.sharp=sharpened?5:0;
  this.interrupted=new Set();this.revived=false;this.action='';this.queue=null;
 }
 has(i){return this.b.keys.has(i)}
 get gap(){return Math.abs(this.y-this.x)}
 get phase(){return this.foe<=160?2:1}
 get done(){return this.foe<=0||this.hp<=0}
 // Input is stamped between ticks. The first possible pose is one tick later.
 trace(type,action,details){
  if(this.events.length>=256)this.events.shift();
  // Replays can share immutable records after the live buffer advances.
  this.events.push(Object.freeze({tick:this.ticks,type,action,...details}));
 }
 push(name){
  if(this.done||!Object.hasOwn(attacks,name))return;
  if(this.queue)this.trace('replaced',this.queue.name,{inputTick:this.queue.inputTick});
  this.trace('input',name);
  this.queue={name,inputTick:this.ticks};
 }
 start(name,move){
  const b=this.b;
  if(this.blade&&['throw','light','heavy'].includes(name))return;
  let [impact,end,cost]=attacks[name];
  if(name==='roll')cost=(this.has(4)?0:24)+(this.has(7)?12:0);
  if(this.sp<cost)return;
  if(name==='heal'){
   if(!this.flasks||this.has(2)||this.hp>=b.health)return;
   this.flasks--;
  }
  if(name==='cast'){
   if(this.blood)this.blood--;
   else if(this.has(12)&&this.hp>22)this.hp-=22;
   else return;
  }
  if(name==='heavy'&&this.has(10)){impact+=14;end+=14}
  this.dir=name==='roll'&&move?move:Math.sign(this.y-this.x)||1;
  const inputTick=this.queue?.inputTick??this.ticks;
  this.trace('pose',name,{inputTick,latency:this.ticks-inputTick});
  this.sp-=cost;this.action=name;this.t=0;this.impact=impact;this.end=end;this.queue=null;
 }
 strike(damage,source=this.action){
  // Credit actual health removed in a hunt. The post absorbs unlimited damage.
  damage=Math.round(damage);
  if(!this.training){
   damage=Math.min(this.foe,damage);
   this.foe-=damage;
  }
  if(!damage)return;
  this.hit=8;this.totalDamage+=damage;
  this.trace('hit',source,{damage});
 }
 resolve(){
  const a=this.action,b=this.b;
  const power=(this.has(16)?3:1)*(this.has(3)&&this.hp<b.health*.35?2:1);
  if(a==='throw'){
   this.blade={x:this.x,dir:this.dir,back:false,hit:false,ticks:0};
   this.trace('release',a);
  }else if(a==='heal'){
   const before=this.hp;
   this.hp=Math.min(b.health,this.hp+b.healing);
   this.trace('heal',a,{amount:this.hp-before});
   if(this.has(17)){this.sp=b.stamina;this.inv=45}
  }else if(a==='cast'){
   if(this.has(13))this.freeze=80;
   if(this.has(14))this.hp=Math.min(b.health,this.hp+55);
   if(!this.has(13)&&!this.has(14))this.strike(b.spell*(this.has(16)?3:1));
   if(this.has(18)&&!this.training)this.y=Math.max(arenaLeft,Math.min(arenaRight,this.x+this.dir*78));
  }else if(a==='light'||a==='heavy'){
   const heavy=a==='heavy', reach=(b.reach+(heavy?26:0))*(heavy&&this.has(10)?3:1);
   if(this.gap>reach||(this.y-this.x)*this.dir<0)return;
   this.strike((b[a]+this.sharp)*power*(!heavy&&this.has(11)?.65:1));
   if(heavy&&this.has(2))this.hp=Math.min(b.health,this.hp+12);
   if(heavy&&this.has(9)&&this.wind&&!this.interrupted.has(this.phase)){
    this.interrupted.add(this.phase);this.wind=0;this.wait=52;
   }
  }
 }
 flight(){
  const blade=this.blade;
  if(!blade)return;
  const from=blade.x;
  blade.ticks++;
  if(blade.back)blade.x+=Math.sign(this.x-from)*Math.min(23,Math.abs(this.x-from));
  else blade.x=Math.max(12,Math.min(1268,from+blade.dir*17));
  // Sweep the whole tick. Each pass owns a single damage opportunity.
  if(!blade.hit&&this.y>=Math.min(from,blade.x)-24&&this.y<=Math.max(from,blade.x)+24){
   this.strike((blade.back?23:14)*(this.has(16)?3:1),blade.back?'return':'outbound');
   blade.hit=true;
  }
  if(blade.back&&blade.x===this.x){
   this.trace('catch','throw',{during:this.action});
   this.blade=null;
  }else if(!blade.back&&(blade.ticks>=25||blade.x===12||blade.x===1268)){
   this.trace('turn','throw',{reason:blade.x===12||blade.x===1268?'wall':'range'});
   blade.back=true;blade.hit=false;
  }
 }
 roll(){
  if(this.t<=18){
   const old=this.x;
   let travel=this.b.travel/18*(this.has(4)?.5:1);
   // No crossing or Passing Cut when the far side has no room to land.
   const wall=this.dir>0?arenaRight:arenaLeft;
   if(!this.training&&(this.y-old)*this.dir>0&&Math.abs(wall-this.y)<bodyGap)
    travel=Math.min(travel,Math.max(0,this.gap-bodyGap));
   this.x+=this.dir*travel;
   if(this.t===3)this.inv=Math.max(this.inv,12+(this.has(7)?8:0));
   if(this.has(5)&&(old-this.y)*this.dir<0&&(this.x-this.y)*this.dir>=0)this.strike(22);
  }else if(!this.training&&this.gap<bodyGap){
   // Ease out of overlap during recovery on the side actually reached.
   const side=Math.sign(this.x-this.y)||this.dir;
   this.x+=(this.y+side*bodyGap-this.x)/(this.end-this.t+1);
  }
 }
 enemyImpact(){
  const p=this.pattern,dir=this.attackDir;
  this.wait=p.rest;
  const behind=(this.x-this.y)*dir<0;
  const outcome=behind||this.gap>p.range?'miss':this.inv?'evade':'wound';
  this.impactCue=Object.freeze({tick:this.ticks,origin:this.y,dir,range:p.range,action:p.name,outcome});
  if(outcome==='miss'){
   this.trace('miss',p.name,{reason:behind?'behind':'range'});
   return;
  }
  if(outcome==='evade'){
   this.trace('evade',p.name);
   if(this.has(15))this.strike(38,'counter');
   return;
  }
  const brace=this.has(8)&&this.action==='heavy'&&this.t<this.impact;
  const damage=Math.min(this.hp,Math.round(p.damage*(1-this.b.armor/100)*(brace?.25:1)));
  this.hp-=damage;
  this.trace('wound',p.name,{damage});
  this.flash=12;
  // Resolve runs before enemy damage. A flask on its impact tick already worked.
  if(this.action==='heal'&&this.t<this.impact){
   this.trace('interrupt','heal');
   this.action='';
  }
  if(this.has(1))this.strike(35,'reflect');
  if(!this.hp&&this.has(0)&&!this.revived){this.revived=true;this.hp=Math.min(30,this.b.health)}
 }
 step(move=0){
  if(this.done)return;
  this.ticks++;
  this.hit=Math.max(0,this.hit-1);this.flash=Math.max(0,this.flash-1);
  this.inv=Math.max(0,this.inv-1);
  if(this.queue&&this.ticks-this.queue.inputTick>9){
   this.trace('expired',this.queue.name,{inputTick:this.queue.inputTick});
   this.queue=null;
  }
  if(this.queue&&(!this.action||(this.has(6)&&this.queue.name==='roll'&&
    ['heavy','light'].includes(this.action)&&this.t>=this.impact)))this.start(this.queue.name,move);
  if(!this.action){
   this.sp=Math.min(this.b.stamina,this.sp+this.b.recovery/60);
   this.dir=Math.sign(this.y-this.x)||1;
   this.x+=move*this.b.speed;
   // Ordinary walking stops on the approach side, including at either wall.
   if(!this.training&&(this.y-this.x)*this.dir<bodyGap)this.x=this.y-this.dir*bodyGap;
  }else{
   this.t++;
   if(this.action==='roll'){
    this.roll();
   }else if(this.t===this.impact||(this.has(11)&&this.action==='light'&&this.t===15))this.resolve();
   if(this.t>=this.end)this.action='';
  }
  this.x=Math.max(arenaLeft,Math.min(arenaRight,this.x));
  this.flight();
  if(this.done)return;
  if(this.freeze){this.freeze--;return}
  if(this.training)return;
  if(this.wait){this.wait--;return}
  if(this.wind){
   if(--this.wind===0){
    this.enemyImpact();
   }
  }else if(this.gap>128)this.y+=Math.sign(this.x-this.y)*(this.phase===1?2.4:3.8);
  else{
   this.pattern=patterns[(this.phase===1?[0,1]:[2,0,2,1])[this.count++%(this.phase===1?2:4)]];
   this.wind=this.pattern.wind;
   this.attackDir=Math.sign(this.x-this.y)||-this.dir;
   this.impactCue=null;
   this.trace('windup',this.pattern.name,{dir:this.attackDir});
  }
 }
}
if(typeof module!=='undefined')module.exports={paths,nodes,connected,allocate,build,Duel};
