// Optional smoke test with Playwright and system Chromium.
const {chromium}=require('playwright'),assert=require('node:assert/strict');
const {pathToFileURL}=require('node:url');
(async()=>{
 const browser=await chromium.launch({executablePath:process.env.CHROME});
 try{
 const p=await browser.newPage({viewport:{width:1280,height:720}});
 await p.addInitScript(()=>{window.requestAnimationFrame=()=>0});
 const errors=[];p.on('pageerror',e=>errors.push(e.message));
 await p.goto(pathToFileURL(require('node:path').resolve(__dirname,'../index.html')).href);
 const ev=code=>p.evaluate(code);
 const key=k=>p.keyboard.press(k);
 const go=async n=>{await ev('keys.add("d");for(let i=0;i<'+n+';i++)tick();keys.clear();draw()')};
 const shot=async name=>{if(process.env.SHOTS)await p.screenshot({path:process.env.SHOTS+'/'+name+'.png'})};
 await ev('draw()');await shot('title');await key('Enter');await go(180);await key('e');await go(44);await key('e');
 assert(await ev('save.accepted'));await key('g');await p.click('#toggle');await p.click('#mode');
 await p.selectOption('#school','16');await p.click('#route');await shot('grid');
 assert(await ev('sandbox.size===20&&owned.size===1'));
 await p.click('#mode');await p.click('#closeMap');await go(132);await key('e');
 await ev('draw()');await shot('duel');
 await ev('for(let i=0;i<800;i++)tick()');assert.equal(await ev('screen'),'fallen');
 await key('Enter');
 const result=await ev(`(()=>{
 // No stat overrides. Respond to the windup using normal actions.
 for(let i=0;i<5000&&screen==='duel';i++){
   if(!fight.action){
    if(fight.wind&&fight.wind<=10)fight.push('roll');
    else if(fight.gap>220&&fight.blood)fight.push('cast');
    else if(!fight.blade&&fight.wait>=18&&fight.sp>=52)fight.push('throw');
    else if(fight.wait>=22&&fight.gap<=146&&fight.sp>=42)fight.push('light');
    else if(fight.wait>=44&&fight.gap<=172&&fight.sp>=56)fight.push('heavy');
   }
   tick();
 }
 return [screen,fight.hp,fight.foe,fight.sp,fight.x,fight.y,fight.wait,fight.wind];
 })()`);
 console.log(result);assert.equal(result[0],'cargo');
 await ev('keys.add(fight.x>1100?"a":"d");for(let i=0;i<240&&Math.abs(fight.x-1100)>6;i++)tick();keys.clear()');
 const postFight=await ev('JSON.stringify([screen,save,fight])');
 await key('p');await ev('for(let i=0;i<160;i++)tick();draw()');await key('e');
 assert(await ev('replay.playing'));
 await key('Escape');assert.equal(await ev('JSON.stringify([screen,save,fight])'),postFight);
 await key('e');await key('e');await ev('draw()');await shot('hive');
 assert(await ev('save.edge&&save.restored&&save.level===4'));
 await p.reload();await key('Enter');assert(await ev('save.edge&&owned.size===1&&screen==="hive"&&!trial'));
 assert.deepEqual(errors,[]);console.log('PASS · ward, contract, trial isolation, death, retry, victory, delivery, upgrade, reload');
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
