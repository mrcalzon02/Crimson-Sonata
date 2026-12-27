'use strict';
// Same unupgraded hunter and defensive rule for all routes. No clock or stat edits.
const assert=require('node:assert/strict');
const {Duel}=require('../rules');
for(const style of ['melee','throw','light','heavy']){
 const d=new Duel([]);
 const allowed=style==='melee'?['heavy','light']:[style];
 const moves={light:[22,40,146],heavy:[42,55,172],throw:[17,52,400]};
 let attempts=0;
 while(!d.done&&d.ticks<5400){
  let move=0;
  if(!d.action){
   if(d.wind&&d.wind<=10)d.push('roll');
   else{
    // Start attacks in recovery. Keep one dodge in reserve.
    const choice=allowed.find(a=>{
     const [opening,reserve,reach]=moves[a];
     return !d.blade&&d.wait>=opening&&d.sp>=reserve&&d.gap<=reach;
    });
    if(choice){d.push(choice);attempts++}
    else if(style!=='throw'&&d.wait&&d.gap>130)move=Math.sign(d.y-d.x);
   }
  }
  d.step(move);
 }
 assert.equal(d.foe,0,style+' must clear by 90 seconds');
 assert(d.hp>0);
 assert.equal(d.blood,1);
 assert.equal(d.flasks,2);
 assert.equal(d.totalDamage,320);
 assert(d.events.length<256,'metrics require full encounter trace');
 const hits=d.events.filter(e=>e.type==='hit');
 assert(hits.every(e=>style==='throw'?['outbound','return'].includes(e.action):allowed.includes(e.action)));
 console.log('PASS',style,d.ticks,'ticks',(d.ticks/60).toFixed(2)+'s',attempts,'attacks',hits.length,'hits',d.hp,'HP');
}
