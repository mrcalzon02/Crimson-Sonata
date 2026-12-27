'use strict';
// Stop on the first failed gate. Run from a clean checkout of the candidate.
const {spawnSync}=require('node:child_process');
const {resolve}=require('node:path');
const root=resolve(__dirname,'..');
const groups=[
 ['Simulation',['rules.test.js','combat.test.js','replay.test.js']],
 ['Encounter comparisons',['strategies.test.js']],
 ['Browser integration',['training.test.js','feel.cjs','browser.cjs']]
];
for(const [stage,files] of groups){
 console.log('\n'+stage);
 for(const file of files){
  const run=spawnSync(process.execPath,[resolve(__dirname,file)],{
   cwd:root,stdio:'inherit',timeout:60000
  });
  if(run.status!==0){
   console.error('STOP',file,run.error?.message??run.signal??run.status);
   process.exit(1);
  }
 }
}
console.log('\nPASS · all seven automated suites. Player review remains separate.');
