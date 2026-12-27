'use strict';
const $=id=>document.getElementById(id);
const c=$('scene').getContext('2d'), m=$('map').getContext('2d');
const gold='#e7bb7e', ivory='#fff2df', red='#dd4057', dark='#100d15', tau=Math.PI*2;
let screen='title', trial=false, selected=0, fight, clock=0, walk=0, pos=180, facing=1, moving=false;
let replay, trainingOrigin;
let save={level:1,ids:[],accepted:false,restored:false,edge:false,blood:1};
const saveKey='sonata.first-hunt.v1';
let volatile=false;
try{
 const data=JSON.parse(localStorage.getItem(saveKey));
 if(data&&[1,2,3,4].includes(data.level)&&Array.isArray(data.ids)&&data.ids.length<=data.level&&connected(new Set(data.ids)))save=data;
}catch{volatile=true}
function persist(){try{localStorage.setItem(saveKey,JSON.stringify(save))}catch{volatile=true}}
let owned=new Set(save.ids), sandbox=new Set();
const active=()=>trial?sandbox:owned, budget=()=>trial?60:save.level;
const keys=new Set(),images={};
for(const name of ['hive','01-06']){
 const img=new Image();img.src='art/'+name+'.png';images[name]=img;
}
function label(ctx,str,x,y,size=18,color=ivory,align='left',font='Georgia'){
 ctx.fillStyle=color;ctx.font=size+'px '+font;ctx.textAlign=align;ctx.fillText(str,x,y);
}
function line(ctx,x,y,u,v,color,width=1){
 ctx.strokeStyle=color;ctx.lineWidth=width;ctx.beginPath();ctx.moveTo(x,y);ctx.lineTo(u,v);ctx.stroke();
}
function oval(ctx,x,y,rx,ry,color){
 ctx.fillStyle=color;ctx.beginPath();ctx.ellipse(x,y,rx,ry,0,0,tau);ctx.fill();
}
function rect(x,y,w,h,col){c.fillStyle=col;c.fillRect(x,y,w,h)}
const text=(...a)=>label(c,...a);
const ui=(str,x,y,size=17,color=ivory,align='left')=>text(str,x,y,size,color,align,'system-ui');
const radial=(s,r)=>[435+Math.sin(s*tau/20)*r,360-Math.cos(s*tau/20)*r];
const point=n=>radial(n.s,42+n.depth*13.5);
paths.forEach(([name,title],i)=>$('school').add(new Option(name+'  /  '+title,i)));
function atlas(msg=''){
 const ids=active(), b=build(ids), n=nodes[selected];
 $('school').value=n.s;
 $('points').textContent=(trial?'Trial':'Hunter')+'  ·  '+(budget()-ids.size)+' / '+budget()+' points free';
 $('details').innerHTML='<small>'+n.type.toUpperCase()+' &nbsp; / &nbsp; '+n.depth+' OF 20</small><h2>'+n.title+'</h2><p>'+n.desc+'</p>';
 $('toggle').textContent=ids.has(selected)?'Refund':'Invest';
 $('note').textContent=msg;
 $('stats').textContent=b.health+' HP   ·   '+b.stamina+' stamina   ·   '+b.light+' / '+b.heavy+' base cuts   ·   '+b.keys.size+' keystones';
 $('mode').textContent=trial?'Use hunter':'Try level 60';
 m.clearRect(0,0,870,720);
 for(const r of [42,109.5,177,244.5,312,319]){
  m.strokeStyle='#614551';m.lineWidth=.7;m.beginPath();m.arc(435,360,r,0,tau);m.stroke();
 }
 for(const a of nodes){
  const p=point(a);
  if(a.depth===1)line(m,435,360,...p,'#87515d');
  for(const link of a.links)if(link>a.id)line(m,...p,...point(nodes[link]),ids.has(a.id)&&ids.has(link)?gold:'#634550',1.5);
 }
 for(const a of nodes){
  const [x,y]=point(a), near=a.depth===1||a.links.some(i=>ids.has(i));
  const r=a.depth===20?8:a.depth%5===0?5:3.8;
  if(a.id===selected)oval(m,x,y,r+4,r+4,'#fff5db');
  oval(m,x,y,r,r,ids.has(a.id)?gold:near?red:a.depth===20?gold:'#8d747a');
  if(!ids.has(a.id))oval(m,x,y,r-1.4,r-1.4,'#1e111d');
 }
 oval(m,435,360,31,31,'#9f3046');oval(m,444,353,24,24,'#24131d');
 paths.forEach(([name],i)=>label(m,name,...radial(i,340),16,i===n.s?ivory:gold,'center'));
}
function change(trace=false){
 const next=new Set(active());
 if(trace){
  for(let id=selected-selected%20;id<=selected;id++)next.add(id);
  if(next.size>budget())return atlas('Too few points for that path.');
 }else if(!allocate(next,selected,budget()))return atlas('Check points and keep a path to the core.');
 if(trial)sandbox=next;else{owned=next;save.ids=[...owned];persist()}
 atlas();
}
$('toggle').onclick=()=>change();
$('route').onclick=()=>change(true);
$('reset').onclick=()=>{active().clear();if(!trial){save.ids=[];persist()}atlas()};
$('mode').onclick=()=>{trial=!trial;atlas()};
$('school').onchange=e=>{selected=+e.target.value*20+19;atlas()};
$('map').onclick=e=>{
 const box=e.target.getBoundingClientRect(),x=(e.clientX-box.left)*870/box.width,y=(e.clientY-box.top)*720/box.height;
 let dist=24;
 for(const n of nodes){
  const [a,b]=point(n),d=Math.hypot(x-a,y-b);
  if(d<dist){selected=n.id;dist=d}
 }
 atlas();
};
function toggleMap(){
 if(screen!=='hive'||!save.accepted)return;
 $('atlas').hidden=!$('atlas').hidden;keys.clear();if(!$('atlas').hidden)atlas();
}
$('closeMap').onclick=toggleMap;
function hive(x=205){
 screen='hive';pos=x;facing=1;keys.clear();replay=null;fight=null;
}
function hunt(training=false){
 if(training&&screen==='hive')trainingOrigin=pos;
 replay=new HuntReplay();
 fight=new Duel(active(),save.edge,training);
 if(!trial)fight.blood=save.blood;
 screen='duel';keys.clear();
}
function interact(){
 if(screen==='title'){if(save.accepted||save.restored)hive();else screen='ward'}
 else if(screen==='ward'&&pos>970)hive();
 else if(screen==='hive'){
  if(Math.abs(pos-425)<112){save.accepted=true;if(!save.restored)save.level=2;persist()}
  else if(pos>970&&(save.accepted||trial))hunt();
  else if(Math.abs(pos-700)<103&&save.restored){save.edge=true;persist()}
 }else if(screen==='fallen')hunt();
 else if(screen==='cargo'&&Math.abs(fight.x-1100)<95){
  if(!save.restored){save.restored=true;save.level=4;save.blood=2;persist()}
  hive(710);
 }
}
addEventListener('keydown',e=>{
 const k=e.key.toLowerCase();
 if(replay?.playing){
  e.preventDefault();
  const delta=k==='arrowleft'?-1:k==='arrowright'?1:0;
  if(delta)replay.seek(delta*(e.shiftKey?15:1));
  else if(!e.repeat){
   if(k==='p'||k==='escape')replay.stop();
   else if(k===' ')replay.togglePause();
   else if(k==='['||k===']'){
    const next=k===']'?replay.impacts.find(i=>i.index>replay.index):
     replay.impacts.findLast(i=>i.index<replay.index);
    if(next)replay.seek(next.index-replay.index);
   }
  }
  return;
 }
 if(e.repeat)return;
 if(k==='g'||(k==='escape'&&!$('atlas').hidden)){toggleMap();return}
 if(!$('atlas').hidden){
  if(e.target.tagName==='SELECT')return;
  if(k.startsWith('arrow')){
   e.preventDefault();const d=selected%20;
   selected=(selected+400+({arrowright:20,arrowleft:-20,arrowup:d<19?1:0,arrowdown:d?-1:0}[k]||0))%400;
   atlas();
  }else if(k==='enter'&&e.target.tagName!=='BUTTON')change();
  return;
 }
 if(k==='p'&&replay){keys.clear();replay.start();return}
 if(k==='t'&&((screen==='hive'&&save.accepted)||(screen==='duel'&&fight.training)))return hunt(true);
 keys.add(k);
 if(k==='escape'&&['duel','fallen','practice','cargo'].includes(screen))return hive(fight.training?trainingOrigin:930);
 if(k==='enter'||k==='e')interact();
 else if(screen==='duel')fight.push(({r:'throw',j:'light',k:'heavy',' ':'roll',q:'cast',f:'heal'})[k]);
});
addEventListener('keyup',e=>keys.delete(e.key.toLowerCase()));
addEventListener('blur',()=>keys.clear());
function tick(){
 if(!$('atlas').hidden)return;
 if(replay?.playing){replay.step();return}
 clock++;
 const move=Number(keys.has('d')||keys.has('arrowright'))-Number(keys.has('a')||keys.has('arrowleft'));
 moving=!!move;
 if(move)walk+=.23;
 if(screen==='duel'){
  fight.step(move);
  replay.record(fight,clock,walk,moving);
  if(fight.hp<=0)screen='fallen';
  else if(!fight.training&&fight.foe<=0)screen=trial||save.restored?'practice':'cargo';
 }else if(screen==='cargo'){fight.x=Math.max(55,Math.min(1225,fight.x+5*move));fight.dir=move||fight.dir}
 else if(['ward','hive'].includes(screen)){pos=Math.max(55,Math.min(1225,pos+move*5));facing=move||facing}
}
function background(place,x,clock){
 rect(0,0,1280,720,'#211b29');
 const img=images[place==='hive'?'hive':'01-06'];
 const pan=(x-640)*.04;
 if(img.naturalWidth){
  // Keep the painted hunter on the title screen and out of the playable lane.
  if(place==='hive'&&screen==='title')c.drawImage(img,-105-pan,0,1490,745);
  else if(place==='hive')c.drawImage(img,-520-pan,-88,1840,920);
  else c.drawImage(img,place==='ward'?2:514,2,508,280,-45-pan,0,1370,720);
 }
 const g=c.createLinearGradient(0,0,0,720);
 ['#070815e8','#100f2233','#0a091177','#07070ffd'].forEach((a,i)=>g.addColorStop([0,.31,.66,1][i],a));
 rect(0,0,1280,720,g);
 for(let i=0;i<65;i++){
  const px=(i*307+Math.sin(clock/80+i)*19+30)%1280,py=595-((clock*.36+i*181)%500);
  oval(c,px,py,i%3*.7+.5,1.6,i%2?'#ffcf8799':'#fff7d977');
 }
}
function ground(){
 rect(0,565,1280,155,'#0b0a11');
 for(let i=0;i<24;i++){
  const x=i*56;
  rect(x,565,55,10+i%3,'#3b3036');rect(x,565,54,2,'#917262');
  line(c,x,579,x+5,591,'#372631',3);
 }
}
function hunter(x,dir,d,clock,walk,moving){
 const step=moving&&!d?.action?Math.sin(walk):0;
 c.save();c.translate(x,564);c.scale(dir,1);
 if(d?.inv)c.globalAlpha=.58;
 if(d?.action==='roll'){
  c.translate(0,-45);c.rotate(Math.min(1,d.t/21)*tau);c.scale(.85,.72);c.translate(0,58);
 }
 const cut=d&&['light','heavy'].includes(d.action);
 const u=cut?Math.max(0,Math.min(1,(d.t-d.impact+6)/12)):0;
 const windup=d?.action==='throw'&&!d.blade;
 const drinking=d?.action==='heal'&&d.t<=25;
 const channel=d?.action==='cast'&&d.t<26;
 const lean=cut?Math.sin(u*Math.PI)*.32:windup?-.16:drinking?-.09:0;
 const stroke=(x,y,a,b,col,w)=>line(c,x,y,a,b,col,w);
 c.lineCap='round';
 for(const j of [-1,1]){
  stroke(0,-64,9+j*(12+step*12),-35,'#292532',15);
  stroke(9+j*(12+step*12),-35,j*(18+step*16),-6,'#14121b',10);
  stroke(j*(18+step*16),-5,j*(18+step*16)+10,-4,'#625765',6);
 }
 c.translate(0,-62+Math.abs(step)*4);c.rotate(lean);
 const sway=Math.sin(clock/11)*5-Math.abs(step)*27;
 c.fillStyle='#9b2038';c.beginPath();c.moveTo(-8,-41);
 c.quadraticCurveTo(-36,8,-59+sway,47);c.lineTo(-28,31);c.lineTo(-45,55);
 c.quadraticCurveTo(8,26,10,-14);c.fill();
 oval(c,-2,-4,18,15,'#2a202d');oval(c,0,-25,13,25,'#211d27');
 oval(c,6,-38,18,13,d?.flash?'#ffb0ab':'#6f6266');stroke(-11,-10,10,-10,gold,3);
 oval(c,3,-60,11,14,'#d7997c');oval(c,-2,-67,13,9,ivory);
 c.strokeStyle='#eadbcd';c.lineWidth=8;c.beginPath();c.moveTo(-10,-64);c.bezierCurveTo(-44,-74,-23,-31,-54+sway,-19);c.stroke();
 stroke(-13,-46,25,-25,'#291c25',10);oval(c,-10,-44,12,8,'#aa844c');
 if(drinking||channel||windup){
  const px=drinking?18:windup?0:46,py=drinking?-56:windup?-23:-42;
  stroke(11,-48,24,-30,'#751932',8);stroke(24,-30,px,py,'#973449',7);
  if(drinking){oval(c,px,py,6,8,'#86e4bc');stroke(14,-60,19,-60,gold,3)}
  if(channel){oval(c,px,py,9+d.t*.5,9+d.t*.5,'#f6456766');oval(c,px,py,6,6,red)}
 }else stroke(11,-48,27,-25,'#751932',7);
 if(!d?.blade){
 c.translate(27,-25);c.rotate(cut?-1.2+u*2.7:windup?-.5-d.t*.1:.35+Math.sin(clock/28)*.06);
 stroke(0,70,0,-114,'#1b1015',7);stroke(-2,70,-2,-114,gold,1.8);
 c.fillStyle='#f3e5ce';c.beginPath();c.moveTo(-12,-116);c.quadraticCurveTo(64,-133,87,-47);
 c.quadraticCurveTo(56,-104,-8,-96);c.fill();oval(c,0,-106,6,6,red);
 }
 c.restore();
 if(d?.blade){
  const z=d.blade;
  c.save();c.translate(z.x,480-23*Math.sin(z.ticks*.14));c.rotate(z.ticks*.51*z.dir);
  line(c,-52,0,54,0,gold,5);
  oval(c,-52,0,6,6,red);
  c.fillStyle=ivory;c.beginPath();c.moveTo(48,-6);c.quadraticCurveTo(75,41,-8,56);
  c.quadraticCurveTo(49,34,38,-4);c.fill();
  c.beginPath();c.arc(0,0,58,-2.1,.2);c.strokeStyle=z.back?gold:red;c.lineWidth=4;c.stroke();c.restore();
 }
 if(cut&&Math.abs(d.t-d.impact)<6){
  c.beginPath();const r=(d.b.reach+(d.action==='heavy'?26:0))*(d.has(10)&&d.action==='heavy'?3:1);
  c.ellipse(x,482,r,74,0,dir===1?-1.3:1.9,dir===1?1.3:4.4);
  c.strokeStyle='#ffdfadce';c.lineWidth=6;c.stroke();
 }
 if(d?.action==='cast'&&d.t>=12&&d.t<26)line(c,x,475,d.y,430,red,26-d.t);
}
function enemy(d,clock){
 const cue=d.impactCue, age=cue?d.ticks-cue.tick:Infinity;
 // A stagger also sets wait. Only a resolved strike may draw the impact.
 const wind=d.wind>0, impact=!wind&&age>=0&&age<25;
 const dir=impact?cue.dir:(wind||d.wait)?d.attackDir:Math.sign(d.x-d.y)||1;
 const move=impact?cue.action:d.pattern?.name;
 const crush=move==='CRUSH', lash=move==='BACKLASH';
 const charge=wind?1-d.wind/d.pattern.wind:0;
 const release=impact?Math.max(0,1-age/14):0;
 const color=impact?({wound:'#ff8278',evade:'#97f4e5',miss:'#dfd4c5'})[cue.outcome]:
  d.freeze?'#92e3ff':'#ffdf97';
 const range=impact?cue.range:(d.pattern?.range??0);
 const origin=impact?(cue.origin??d.y):d.y;
 const length=Math.min(range,dir===1?1280-origin:origin);
 const lean=charge*(lash?-34:crush?-5:-22)+release*(crush?8:30);
 const tilt=(Math.max(51,Math.min(1229,d.y+dir*lean))-d.y)*dir;
 const lift=charge*(crush?68:lash?-20:24)-release*(crush?54:lash?-30:15);
 const y=427+Math.sin(clock/13)*7*(1-charge)*(1-release)-lift;
 c.save();c.translate(d.y,0);c.scale(dir,1);c.lineCap='round';
 function tendril(x1,y1,x2,y2,x3,y3,width,tint){
  c.beginPath();c.moveTo(tilt,y);c.bezierCurveTo(x1,y1,x2,y2,x3,y3);
  c.strokeStyle='#160f20';c.lineWidth=width;c.stroke();
  c.strokeStyle=d.freeze?'#7bdee7':tint;c.lineWidth=width*.24;c.stroke();
 }
 for(let i=-3;i<=3;i++){
  const wave=Math.sin(clock*.04+i*4);
  tendril(i*24,y-95*wave,-i*19,y+98,i*(27+charge*8),532+wave*12,16,i%2?'#94354a':'#582338');
 }
 // A raised hammer, a coiled pair of whips, or a single hooked claw.
 if(wind||release){
  for(let i=0;i<(crush?3:lash?2:1);i++){
   const reach=(length-10)*(crush ? .28+.29*i : 1-i*.14);
   const ready=Math.min(length-19,crush?35+charge*48+i*16:lash?22+charge*37+i*32:53+charge*36);
   const height=crush?y-40:lash?y-125+i*49:y-80;
   // Start uncoiling in the final three ticks. Connect only at impact.
   const snap=wind?Math.max(0,1-d.wind/4)**3:1;
   const strikeY=crush?544:lash?420+i*95:480;
   const tip=wind?ready+(reach-ready)*snap:reach*release;
   const h=wind?height+(strikeY-height)*snap:y+(strikeY-y)*release;
   tendril(tilt-35,y-90,tip+(lash?-52:35),h+(lash?-25:-63),tip,h,crush?28:18,'#cf4c5d');
   if(crush){
    oval(c,tip,h,18,21,'#321727');oval(c,tip,h,10,14,color);
   }else{
    c.fillStyle=color;c.beginPath();c.moveTo(tip-8,h-7);
    c.quadraticCurveTo(tip+11,h+11,tip-(lash?-8:36),h+32);
    c.quadraticCurveTo(tip+19,h+26,tip+8,h-7);c.fill();
   }
  }
 }
 oval(c,tilt,y,49+release*8,66-release*16,d.hit?'#fee0b6':'#1c1624');
 for(let i=-2;i<=2;i++)line(c,tilt+i*10,y-44,tilt+i*23,y-72+Math.abs(i)*6,'#d8b99b',6);
 oval(c,tilt+5,y,34,12+charge*17,red);
 oval(c,tilt+17,y,10,11+charge*13,ivory);
 oval(c,tilt+20,y,3,10,'#240f22');
 c.restore();
 if(!wind&&!impact)return;
 // Clip only the visible range at the wall. The fill still times the full windup.
 c.save();c.translate(origin,0);c.scale(dir,1);
 if(wind){
  rect(0,549,length,16,'#180e1bed');
  rect(0,553,length,9,d.freeze?'#38657b':'#c13651');
  rect(0,553,length*charge,9,color);
  for(let x=13;x<length-6;x+=30){
   line(c,x,553,x+5,557,'#37162b',2);line(c,x+5,557,x,562,'#37162b',2);
  }
  rect(length-3,535,3,30,color);
 }else if(release){
  c.globalAlpha=release;
  rect(0,552,length,12,color);
  for(let x=7;x<length;x+=15)line(c,x,548,x,548-(crush?63:27)*release*(.65+.32*Math.cos(x)),color,3);
 }
 c.restore();
 const caption=impact?({wound:'HIT',evade:'EVADED',miss:'MISSED'})[cue.outcome]:d.freeze?'STILL':move;
 const x=Math.max(94,Math.min(1186,origin+dir*length*.3));
 rect(x-82,204,164,39,'#100d15ed');
 ui(caption,x-15*dir,230,18,color,'center');
 for(const sign of [-1,1])line(c,x+dir*54,223+sign*7,x+dir*62,223,color,3);
}
function mark(x,str,on=true){
 if(on){c.shadowBlur=25;c.shadowColor=gold}
 line(c,x,489,x,560,on?gold:'#777',3);oval(c,x,480,6,9,on?ivory:'#777');c.shadowBlur=0;
 const a=Math.min(1160,Math.max(119,x));
 rect(a-108,309,216,36,'#100e18e6');ui(str,a,333,16,on?ivory:'#b0a2aa','center');
}
function bar(x,y,w,v,col){rect(x,y,w,10,'#42343e');rect(x,y,w*v,10,col)}
function draw(){
 const snapshot=replay?.current(), d=snapshot?.d??fight, time=snapshot?.clock??clock;
 const battle=['duel','fallen','practice','cargo'].includes(screen);
 background(d?.training?'hive':battle?'tram':screen==='ward'?'ward':'hive',battle?d.x:pos,time);
 if(screen==='title'){
  rect(0,0,1280,720,'#0b07116b');
  ui('N Y O N     /     F I R S T   H U N T',640,209,17,gold,'center');
  text('Crimson Sonata',640,327,112,ivory,'center');
  line(c,385,377,895,377,gold);oval(c,640,377,6,6,gold);
  text('A blood moon above. The last lights of humanity below.',640,432,24,ivory,'center');
  ui(save.accepted?'ENTER    /    RETURN TO THE HIVE':'ENTER    /    AWAKEN',640,576,19,gold,'center');
  return;
 }
 ground();
 let hint='',help='A / D    Move       ·       E    Interact';
 if(!battle){
  ui(screen==='ward'?'01    /    THE WAKING WARD':'SANCTUARY    /    THE HIVE',55,61,18,gold);
  ui((trial?'TRIAL  60':'LEVEL  0'+save.level)+(volatile?'    ·    SESSION ONLY':''),1220,61,17,ivory,'right');
  if(screen==='ward'){
   hint='Every bed holds a body. The call bell is ringing in yours.';
   mark(1100,'E   ·   Follow the bell');
  }else{
   if(save.accepted)help+='       ·       G    Blood Atlas       ·       T    Training';
   mark(700,save.edge?'Scythe    +5':save.restored?'E   ·   Hone scythe':'Forge   /   Offline',save.restored);
   mark(1100,trial||save.restored?'E   ·   Practice':'E   ·   Tram Grave',save.accepted||trial);
   if(save.restored){
    for(let i=0;i<6;i++){rect(327+i*34,290,23,74,'#ffd68988');oval(c,339+i*34,340,32,59,'#ffbb581a')}
   }
   mark(425,save.restored?'Clinic   /   Online':save.accepted?'Ward keeper':'E   ·   Ward keeper');
   if(save.accepted||trial)ui('R    /    RETURNING CRESCENT     •     First scythe art',55,99,16,ivory);
   hint=trial?'Trial hunt   /   Your build is temporary. No contract rewards.':
    save.restored?'“Hear that? Six pumps working again. Six beds we can fill.”':
    save.accepted?'“The last tram carried our pump cells. Kill the Tollkeeper and bring them home.”':
    '“You came out of that ward alive?”   Speak to the keeper at the first lamp.';
  }
  hunter(pos,facing,null,clock,walk,moving);
 }else{
  ui('BLOOD HUNTER     /     '+d.hp+' HP',55,52,17,ivory);
  bar(55,68,338,d.hp/d.b.health,red);bar(55,84,338,d.sp/d.b.stamina,'#80d8bb');
  ui('Blood   '+d.blood+'     •     Flasks   '+d.flasks+(trial?'     •     TRIAL':''),55,121,16,gold);
  if(d.training){
   trainingHud(d);trainingTarget(d);
  }else{
   ui('THE TOLLKEEPER    /    '+(d.phase===1?'I':'II'),1225,52,17,ivory,'right');
   bar(840,68,385,d.foe/320,'#de735c');
   if(d.foe>0)enemy(d,time);
  }
  if(!snapshot&&screen==='cargo')mark(1100,'E   ·   Pump cells');
  hunter(d.x,d.dir,snapshot||screen==='duel'?d:null,time,snapshot?.walk??walk,snapshot?.moving??moving);
  if(d.blade)ui(d.blade.back?'CATCH   /   Returning':'SCYTHE   /   In flight',55,152,16,ivory);
  if(snapshot){
   replayHud(d);
   return;
  }
  const interruption=d.events.findLast(e=>e.type==='interrupt');
  hint=d.training?'Throw through the ring. Dodge as the blade returns.':
    screen==='cargo'?'Recover the pump cells and return to the Hive.':
    interruption&&d.ticks-interruption.tick<75?'Flask interrupted. Drink during a longer opening.':
    d.wind?'Roll past the Tollkeeper or step outside the marked reach.':
    'Watch which way the Tollkeeper turns. Strike during recovery.';
  help='A / D   Move     J   Cut     K   Reap     R   Throw     Space   Dodge     Q   Blood     F   Flask     P   Replay     '+
    (d.training?'T   Reset     Esc   Hive':'Esc   Retreat');
  if(screen==='fallen'||screen==='practice'){
   rect(0,0,1280,720,'#0a0713be');
   text(screen==='fallen'?'The bell tolls again':'Hunt complete',640,342,67,ivory,'center');
   ui((screen==='fallen'?'ENTER   /   Retry           ':'')+'P   /   Replay           ESC   /   Hive',640,406,21,gold,'center');
   return;
  }
 }
 text(hint,640,629,23,ivory,'center');ui(help,640,682,17,gold,'center');
}
function replayHud(d){
 const last=d.events.findLast(e=>e.type!=='input');
 const cue=d.impactCue;
 const impact=cue&&cue.tick===d.ticks;
 let detail='Approach';
 if(impact){
  const result=d.events.findLast(e=>e.type===cue.outcome&&e.tick===cue.tick);
  const why=cue.outcome==='miss'?(result?.reason==='behind'?'Passed behind':'Out of reach'):
   cue.outcome==='evade'?'Evaded':'Hit for '+result.damage+' HP';
  detail=cue.action+'   ·   '+why;
 }else if(d.wind){
  detail=d.pattern.name+'  '+(d.attackDir===1?'→':'←')+'   ·   '+
   (d.freeze?'Frozen':d.wind+' ticks to impact');
 }else if(last){
  detail=last.action+'  ·  '+last.type+
   (last.damage!=null?'  '+last.damage+' HP':last.latency!=null?'  +'+last.latency+' ticks':'')+
   '   /   tick '+last.tick;
 }
 const x=55,w=1170;
 rect(x,600,w,4,'#54424b');
 rect(x,600,w*replay.progress,4,gold);
 for(const marker of replay.impacts){
  const mx=x+w*marker.index/Math.max(1,replay.length-1);
  const color={wound:'#ff667c',evade:'#80d8bb',miss:'#f2d39d'}[marker.outcome];
  oval(c,mx,602,7,7,dark);
  if(marker.outcome==='miss')line(c,mx-4,602,mx+4,602,color,3);
  else if(marker.outcome==='wound')rect(mx-4,598,8,8,color);
  else oval(c,mx,602,4,4,color);
 }
 const cursor=x+w*replay.progress;
 line(c,cursor,589,cursor,595,ivory,3);line(c,cursor,609,cursor,615,ivory,3);
 ui(replay.paused?'REPLAY    /    PAUSED':'REPLAY    /    ¼ SPEED',55,647,18,gold);
 text(detail,640,647,24,ivory,'center');
 ui('TICK    '+d.ticks,1225,647,18,gold,'right');
 const jumps=replay.impacts.length?'      [  ]   Strike':'';
 ui('Space   '+(replay.paused?'Play':'Pause')+'      ←  →   Frame      Shift + ←  →   15 frames'+jumps+'      P / Esc   Exit replay',640,689,16,ivory,'center');
}
let prev=performance.now(),acc=0;
function frame(now){
 acc+=Math.min(100,now-prev);prev=now;
 while(acc>=1000/60){tick();acc-=1000/60}
 if($('atlas').hidden)draw();
 requestAnimationFrame(frame);
}
requestAnimationFrame(frame);
