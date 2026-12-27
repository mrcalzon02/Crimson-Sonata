'use strict';
const {chromium}=require('playwright');
const {pathToFileURL}=require('node:url');
const path=require('node:path');
const assert=require('node:assert/strict');
(async()=>{
 const browser=await chromium.launch({executablePath:process.env.CHROME});
 try{
  const page=await browser.newPage({viewport:{width:1280,height:720}});
  const errors=[];
  page.on('pageerror',e=>errors.push(e.message));
  // Advance the normal tick loop explicitly so keyboard timing is reproducible.
  await page.addInitScript(()=>{window.requestAnimationFrame=()=>0});
  await page.goto(pathToFileURL(path.resolve(__dirname,'../index.html')).href);
  const ev=code=>page.evaluate(code), press=k=>page.keyboard.press(k);
  const step=n=>ev('for(let i=0;i<'+n+';i++)tick();draw()');
  const walkRight=async n=>{await page.keyboard.down('d');await step(n);await page.keyboard.up('d')};
  const shot=async file=>{
   if(process.env.SHOTS)await page.screenshot({path:path.join(process.env.SHOTS,file+'.png')});
  };
  const saved=()=>ev('localStorage.getItem(saveKey)');
  const state=()=>ev('JSON.stringify([screen,fight,clock,walk,save])');
  await press('Enter');await walkRight(180);await press('e');await press('t');
  assert.equal(await ev('screen'),'hive');
  await walkRight(44);await press('e');await step(1);await shot('keeper');
  const before=await saved();
  await press('t');await press('r');await step(24);
  assert.equal(await ev('fight.totalDamage'),14);
  await shot('training');
  await step(36);
  assert(await ev('fight.training && fight.totalDamage===37 && !fight.blade'));
  const live=await state();
  await press('p');await step(92);await shot('replay');
  assert.equal(await ev('replay.current().d.ticks'),24);
  for(const k of ['q','f','r','j','t','e','Enter','Space','g','d'])await press(k);
  await step(148);
  assert.equal(await state(),live);
  assert(await ev('!replay.playing && !keys.size'));
  await press('p');await step(32);await press('Escape');
  assert.equal(await state(),live);
  await press('t');assert(await ev('!fight.ticks&&!fight.totalDamage&&!replay.current()&&!replay.start()'));
  await walkRight(50);
  for(let i=0;i<10;i++){await press('k');await step(100)}
  assert(await ev('screen==="duel"&&fight.totalDamage>320&&fight.hp===100&&!save.restored'));
  await press('Escape');assert(await ev('screen==="hive"&&pos===425&&!replay'));
  assert.equal(await saved(),before);
  await press('g');await page.click('#mode');await page.selectOption('#school','16');
  await page.click('#route');await press('g');await press('t');await press('r');await step(60);
  assert(await ev('fight.hp===1&&fight.totalDamage===111'));
  await press('Escape');await press('g');await page.click('#mode');await press('g');
  await walkRight(135);await press('e');await step(300);
  const duel=await state();
  await press('p');await step(500);await press('p');
  assert.equal(await state(),duel);
  await step(600);assert.equal(await ev('screen'),'fallen');
  const death=await state();
  await press('p');await step(1300);await shot('wound');
  await press('Escape');assert.equal(await state(),death);
  await press('Enter');await press('p');
  assert(await ev('screen==="duel"&&!replay.playing&&fight.hp===100&&!fight.training'));
  assert.equal(await saved(),before);
  assert.deepEqual(errors,[]);
  console.log('PASS · training access, reset, trial, no rewards, replay input isolation, resume, death and retry');
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
