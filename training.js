'use strict';

// All animation uses duel time so a paused replay holds its exact impact frame.
function trainingTarget(d){
 const hit=d.events.findLast(e=>e.type==='hit');
 const age=hit?d.ticks-hit.tick:Infinity;
 const iron='#1c1823', bronze='#9b6243', brass='#efc284';
 c.save();
 c.translate(d.y,467);
 oval(c,0,97,69,5,'#0a0913bb');
 rect(-9,-72,18,166,iron);
 rect(-6,-72,3,166,bronze);
 rect(-16,55,32,8,brass);
 rect(-23,83,46,5,bronze);
 rect(-42,88,84,10,iron);
 rect(-42,88,84,2,brass);
 // The upper bell, twin banners and iron braces share one axle.
 for(const side of [-1,1]){
  c.save();c.scale(side,1);
  line(c,5,55,33,88,iron,9);
  line(c,6,55,34,88,bronze,2);
  c.fillStyle='#831e36';
  c.beginPath();c.moveTo(29,-39);c.lineTo(52,-39);
  c.lineTo(48,68);c.lineTo(41,53);c.lineTo(33,60);c.fill();
  line(c,49,-39,45,55,brass);
  line(c,0,-40,61,-40,iron,9);
  line(c,0,-43,61,-43,brass,2);
  oval(c,60,-40,4,6,brass);
  line(c,56,-36,56,-14,bronze,2);
  oval(c,56,-13,3,5,brass);
  c.restore();
 }
 oval(c,0,-79,11,11,iron);
 oval(c,0,-79,7,7,brass);
 oval(c,0,-79,5,5,iron);
 c.fillStyle=bronze;c.beginPath();c.moveTo(-23,-54);
 c.bezierCurveTo(-10,-57,-19,-77,0,-77);
 c.bezierCurveTo(19,-77,10,-57,23,-54);c.fill();
 line(c,-23,-55,23,-55,brass,3);
 line(c,-8,-72,-12,-59,brass,3);
 for(const [r,color] of [[49,iron],[45,brass],[43,bronze],[37,iron],[33,brass],[31,'#481729'],[24,red],[19,'#891931']])
  oval(c,0,0,r,r,color);
 c.save();
 for(let i=0;i<16;i++){
  line(c,0,-38,0,-43,i%4?brass:ivory,i%4?1:3);
  c.rotate(tau/16);
 }
 c.restore();
 c.shadowBlur=d.hit?25:12;c.shadowColor=d.hit?ivory:red;
 oval(c,0,0,d.hit?24:12,d.hit?24:12,d.hit?ivory:red);
 c.shadowBlur=0;
 oval(c,0,0,5,5,ivory);
 if(age<12){
  c.save();c.globalAlpha=1-age/12;
  c.rotate(-.17);
  for(let i=0;i<12;i++){
   const radius=35+age*4;
   line(c,0,radius,0,radius+(i%2?12:29),ivory,2);
   c.rotate(tau/12);
  }
  c.restore();
 }
 if(age<38){
  c.globalAlpha=Math.min(1,(38-age)/12);
  c.shadowColor='#100d15';c.shadowBlur=6;
  text(String(hit.damage),0,-112-age*.8,32,ivory,'center');
 }
 c.restore();
}

function trainingHud(d){
 const pose=d.events.findLast(e=>e.type==='pose');
 const hit=d.events.findLast(e=>e.type==='hit');
 c.save();
 rect(488,29,737,115,'#0c0a14c9');
 ui('TRAINING    /    Brass effigy',508,55,17,gold);
 ui('60 Hz     ·     Tick '+d.ticks,1205,55,16,gold,'right');
 line(c,508,67,1205,67,'#b794646e');
 const metric=(x,width,title,value)=>{
  ui(title,x,92,15,'#dcbda9');
  c.font='22px system-ui';
  c.fillStyle=ivory;
  c.fillText(value,x,125,width);
 };
 metric(508,170,'TOTAL DAMAGE',String(d.totalDamage));
 metric(700,200,'INPUT TO POSE',pose?pose.action+'  ·  '+pose.latency+(pose.latency===1?' tick':' ticks'):'—');
 metric(920,285,'LAST HIT',hit?hit.action+'  ·  Tick '+hit.tick:'—');
 c.restore();
}
