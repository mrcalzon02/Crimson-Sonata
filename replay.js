'use strict';

// One buffer per encounter. Only the renderer sees these frames. Playback
// never steps a Duel, reissues an input or touches a checkpoint.
class HuntReplay {
 #frames=new Array(6*60);
 #next=0;
 #count=0;
 #elapsed=0;
 #playing=false;
 #build;
 #events=Object.freeze([]);
 #lastEvent;

 record(d,clock,walk,moving){
  if(this.#playing)return;
  // Builds are fixed until the next hunt. Hide the mutable Set behind has().
  if(!this.#build){
   const keys=new Set(d.b.keys);
   this.#build=Object.freeze({...d.b,keys:Object.freeze({has:i=>keys.has(i),size:keys.size})});
  }
  // Trace entries are append-only. Share the frozen history between frames,
  // including after the combat log reaches its cap and starts dropping entries.
  const log=d.events||[], last=log[log.length-1];
  if(last!==this.#lastEvent||log.length!==this.#events.length){
   this.#lastEvent=last;
   this.#events=Object.freeze(log.map(e=>Object.isFrozen(e)?e:Object.freeze({...e})));
  }
  const view=Object.freeze({
   b:this.#build,has:this.#build.keys.has,events:this.#events,
   ticks:d.ticks,training:d.training,totalDamage:d.totalDamage,
   hp:d.hp,sp:d.sp,blood:d.blood,flasks:d.flasks,foe:d.foe,phase:d.phase,
   x:d.x,y:d.y,dir:d.dir,t:d.t,action:d.action,impact:d.impact,end:d.end,
   inv:d.inv,hit:d.hit,flash:d.flash,wind:d.wind,wait:d.wait,freeze:d.freeze,
   blade:d.blade&&Object.freeze({...d.blade}),
   pattern:d.pattern&&Object.freeze({...d.pattern})
  });
  this.#frames[this.#next]=Object.freeze({d:view,clock,walk,moving});
  this.#next=(this.#next+1)%this.#frames.length;
  this.#count=Math.min(this.#frames.length,this.#count+1);
 }

 get playing(){return this.#playing}
 get progress(){
  if(!this.#playing)return 0;
  return this.#count===1?1:this.#index/(this.#count-1);
 }
 get #index(){return Math.floor(this.#elapsed/4)}
 start(){
  if(!this.#count||this.#playing)return false;
  this.#elapsed=0;
  this.#playing=true;
  return true;
 }
 current(){
  if(!this.#playing)return null;
  const n=this.#frames.length;
  return this.#frames[(this.#next+n-this.#count+this.#index)%n];
 }
 step(){
  if(!this.#playing)return false;
  if(++this.#elapsed>=4*this.#count)this.stop();
  return this.#playing;
 }
 stop(){this.#playing=false}
}
if(typeof module!=='undefined')module.exports={HuntReplay};
