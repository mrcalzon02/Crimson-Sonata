'use strict';
// Use the production accumulator with synthetic display timestamps. This is a
// determinism check, not a hardware FPS measurement.
const {chromium}=require('playwright');
const {pathToFileURL}=require('node:url');
const path=require('node:path');
const assert=require('node:assert/strict');
(async()=>{
 const browser=await chromium.launch({executablePath:process.env.CHROME});
 try{
  const page=await browser.newPage({viewport:{width:1280,height:720}});
  const errors=[];
  page.on('pageerror',err=>errors.push(err.message));
  await page.addInitScript(()=>{window.requestAnimationFrame=()=>0});
  await page.goto(pathToFileURL(path.resolve(__dirname,'../index.html')).href);
  const key=k=>page.keyboard.press(k),ev=s=>page.evaluate(s);
  const shot=async file=>{
   if(process.env.SHOTS)await page.screenshot({path:path.join(process.env.SHOTS,file+'.png')});
  };
  await ev(`window.cadenceRun=(hz,end)=>{
   const count=end*hz/60;
   while(window.sample<count)frame(window.epoch+(++window.sample)*1000/hz+0.01);
   return fight.ticks;
  }`);
  let expected;
  for(const hz of [30,60,120]){
   await ev('hunt();window.epoch=prev;window.sample=0;acc=0');
   const until=async end=>assert.equal(await ev('cadenceRun('+hz+','+end+')'),end);
   await until(246);
   assert(await ev('fight.wind===20&&fight.attackDir===-1'));
   await key('Space');await until(312);
   assert(await ev('fight.hp===100&&fight.x>fight.y&&fight.attackDir===1'));
   await page.keyboard.down('d');await until(380);await page.keyboard.up('d');
   const events=await ev('fight.events');
   assert.deepEqual(events.filter(e=>e.type==='miss').map(e=>[e.tick,e.reason]),[[266,'behind'],[379,'range']]);
   const live=await ev('JSON.stringify(fight)');
   if(expected)assert.equal(live,expected);
   expected=live;
   await key('p');await key(']');await ev('draw()');
   assert(await ev('replay.current().d.ticks===266&&replay.current().d.impactCue.dir===-1'));
   if(hz===60)await shot('behind');
   await key(']');await ev('draw()');
   assert(await ev('replay.current().d.ticks===379&&replay.current().d.impactCue.dir===1'));
   if(hz===60)await shot('range');
   await key('[');await ev('draw()');
   assert.equal(await ev('replay.current().d.ticks'),266);
   await key('Escape');assert.equal(await ev('JSON.stringify(fight)'),live);
  }
  assert.deepEqual(errors,[]);
  console.log('PASS · identical outcomes at synthetic 30/60/120 Hz, crossing, range and strike navigation');
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
