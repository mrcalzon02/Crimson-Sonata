'use strict';

// One buffer per encounter. Only the renderer sees these frames. Playback
// never steps a Duel, reissues an input or touches a checkpoint.
class HuntReplay {
 #frames=new Array(6*60);
 #next=0;
 #count=0;
 #elapsed=0;
 #playing=false;
 #paused=false;
 #impacts;
 #build;
 #events=Object.freeze([]);
 #lastEvent;

 record(d,clock,walk,moving){
  if(this.#playing)return;
  this.#impacts=undefined;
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
   attackDir:d.attackDir,
   impactCue:d.impactCue&&Object.freeze({...d.impactCue}),
   blade:d.blade&&Object.freeze({...d.blade}),
   pattern:d.pattern&&Object.freeze({...d.pattern})
  });
  this.#frames[this.#next]=Object.freeze({d:view,clock,walk,moving});
  this.#next=(this.#next+1)%this.#frames.length;
  this.#count=Math.min(this.#frames.length,this.#count+1);
 }

 get playing(){return this.#playing}
 get paused(){return this.#paused}
 get length(){return this.#count}
 get index(){return this.#playing?this.#index:0}
 // A cue may linger on screen for multiple ticks. Mark only the original
 // strike, even if recording began mid-cue or the ring dropped its first tick.
 get impacts(){
  if(this.#impacts)return this.#impacts;
  const marks=[],seen=new Set();
  for(let index=0;index<this.#count;index++){
   const {ticks,impactCue:cue}=this.#frame(index).d;
   if(!cue||cue.tick!==ticks||seen.has(ticks))continue;
   seen.add(ticks);
   marks.push(Object.freeze({index,outcome:cue.outcome}));
  }
  return this.#impacts=Object.freeze(marks);
 }
 get progress(){
  if(!this.#playing)return 0;
  return this.#count===1?1:this.#index/(this.#count-1);
 }
 get #index(){return Math.floor(this.#elapsed/4)}
 start(){
  if(!this.#count||this.#playing)return false;
  this.#elapsed=0;
  this.#paused=false;
  this.#playing=true;
  return true;
 }
 #frame(index){
  const n=this.#frames.length;
  return this.#frames[(this.#next+n-this.#count+index)%n];
 }
 current(){return this.#playing?this.#frame(this.#index):null}
 togglePause(){
  if(this.#playing)this.#paused=!this.#paused;
  return this.#paused;
 }
 // Move in recorded ticks, independent of the playback speed. Seeking lands
 // at the beginning of the chosen frame so it lasts all four steps on resume.
 seek(deltaFrames){
  if(!this.#playing||!Number.isInteger(deltaFrames))return false;
  const index=Math.max(0,Math.min(this.#count-1,this.#index+deltaFrames));
  this.#elapsed=4*index;
  this.#paused=true;
  return true;
 }
 step(){
  if(!this.#playing)return false;
  if(this.#paused)return true;
  if(++this.#elapsed>=4*this.#count)this.stop();
  return this.#playing;
 }
 stop(){this.#playing=false;this.#paused=false}
}
if(typeof module!=='undefined')module.exports={HuntReplay};
