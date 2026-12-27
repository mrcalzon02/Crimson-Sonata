// Fixed snapshots isolate the renderer from combat timing. No art downloads required.
const assert=require('node:assert/strict');
const {chromium}=require('playwright');
const {resolve}=require('node:path');
const {pathToFileURL}=require('node:url');
(async()=>{
 const browser=await chromium.launch({executablePath:process.env.CHROME});
 try{
  const page=await browser.newPage({viewport:{width:1280,height:720}});
  await page.addInitScript(()=>{window.requestAnimationFrame=()=>0});
  await page.goto(pathToFileURL(resolve(__dirname,'../index.html')).href);
  const checks=await page.evaluate(()=>{
   const labels=[],checks=[];
   const fill=c.fillText.bind(c);
   c.fillText=(label,x,y,...args)=>{
    const half=c.measureText(label).width/2;
    if(x-half<0||x+half>1280||y<180||y>310)throw Error('Caption outside cue lane');
    labels.push(label);fill(label,x,y,...args);
   };
   const alpha=x=>c.getImageData(x,560,1,1).data[3];
   for(const pattern of patterns)for(const dir of [-1,1]){
    const d={y:640,x:640-dir*70,ticks:90,attackDir:dir,pattern,wind:1};
    function paint(){
     labels.length=0;c.clearRect(0,0,1280,720);enemy(d,d.ticks);
     if(!c.getTransform().isIdentity||c.globalAlpha!==1)throw Error('Canvas state leaked');
     return labels.join();
    }
    const wind=paint(),reach=pattern.range;
    // Hunter already crossed behind the eye. The warning must stay locked.
    checks.push(wind===pattern.name&&alpha(640+dir*(reach-6))>0&&
     alpha(640-dir*20)===0&&alpha(640+dir*(reach+3))===0);
    d.y=dir===1?1225:55;checks.push(paint()===pattern.name&&alpha(d.y+dir*49)>0);
    d.freeze=9;checks.push(paint()==='STILL');
    d.freeze=0;d.wind=0;d.wait=52;d.y=640;
    checks.push(paint()===''&&alpha(640+dir*50)===0); // stagger
    for(const [outcome,label] of [['wound','HIT'],['evade','EVADED'],['miss','MISSED']]){
     d.impactCue=Object.freeze({tick:d.ticks,origin:640,dir,range:reach,action:pattern.name,outcome});
     checks.push(paint()===label&&alpha(640+dir*50)>0&&alpha(640-dir*50)===0);
     const frame=c.canvas.toDataURL();
     clock+=60;paint();checks.push(frame===c.canvas.toDataURL());
     d.ticks+=25;checks.push(paint()===''&&alpha(640+dir*50)===0);
    }
   }
   return checks;
  });
  assert.equal(checks.length,78);
  checks.forEach((pass,i)=>assert(pass,'cue check '+i));
  console.log('PASS · all patterns, both directions, edges, freeze, stagger, outcomes and replay');
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
