// Optional Chromium check. Exercise the actual Canvas helpers with fixed duel snapshots.
const assert=require('node:assert/strict');
const {chromium}=require('playwright');
const {resolve}=require('node:path');
const {pathToFileURL}=require('node:url');
(async()=>{
 const browser=await chromium.launch({executablePath:process.env.CHROME});
 try{
  const page=await browser.newPage();
  await page.addInitScript(()=>{window.requestAnimationFrame=()=>0});
  await page.goto(pathToFileURL(resolve(__dirname,'../index.html')).href);
  const results=await page.evaluate(()=>{
   const labels=[];
   const fill=c.fillText.bind(c);
   c.fillText=(label,...args)=>{labels.push(label);fill(label,...args)};
   const d={y:550,hit:0,ticks:0,events:[],totalDamage:0};
   function paint(){
    labels.length=0;
    c.clearRect(0,0,1280,720);
    trainingHud(d);trainingTarget(d);
    return [...labels];
   }
   const idle=paint();
   d.events.push({type:'pose',action:'throw',latency:1,tick:1},
    {type:'hit',action:'outbound',damage:14,tick:24},
    {type:'hit',action:'return',damage:23,tick:38});
   d.totalDamage=37;d.ticks=38;d.hit=8;
   const impact=paint(),frame=c.canvas.toDataURL();
   clock+=60;paint();
   const replayMatches=frame===c.canvas.toDataURL();
   d.ticks+=60;d.hit=0;
   const after=paint();
   return {idle,impact,replayMatches,after,identity:c.getTransform().isIdentity};
  });
  assert.equal(results.idle.filter(t=>t==='—').length,2);
  for(const value of ['37','throw  ·  1 tick','return  ·  Tick 38','23'])
   assert(results.impact.includes(value),value);
  assert(results.replayMatches&&results.identity);
  assert(!results.after.includes('23')&&results.after.includes('37'));
  console.log('PASS · effigy feedback, HUD timing, frozen replay, canvas transform');
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
