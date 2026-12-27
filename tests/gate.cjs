'use strict';
// Qualify one committed tree. Never write a branch, create a commit or publish.
const {execFileSync}=require('node:child_process');
const {mkdtempSync,rmdirSync}=require('node:fs');
const {tmpdir}=require('node:os');
const {resolve,join,delimiter}=require('node:path');
const root=resolve(__dirname,'..');
const git=(cwd,...args)=>execFileSync('git',args,{cwd,encoding:'utf8'}).trim();
function clean(cwd){
 const changes=git(cwd,'status','--porcelain','--untracked-files=normal');
 if(changes)throw new Error('Uncommitted changes in '+cwd+'\n'+changes);
}
function pin(cwd){
 return {
  commit:git(cwd,'rev-parse','--verify','HEAD'),
  tree:git(cwd,'rev-parse','HEAD^{tree}')
 };
}
function verify(cwd,source){
 clean(cwd);
 const current=pin(cwd);
 if(current.commit!==source.commit||current.tree!==source.tree)
  throw new Error('Checkout changed during qualification');
}
function qualify(){
 clean(root);
 const source=pin(root);
 console.log('Checking',source);
 const temp=mkdtempSync(join(tmpdir(),'sonata-'));
 const dir=join(temp,'candidate');
 git(root,'worktree','add','--detach',dir,source.commit);
 try{
  verify(dir,source);
  // Permit an existing Playwright installation alongside the project.
  const env={...process.env,NODE_PATH:[...module.paths,process.env.NODE_PATH].filter(Boolean).join(delimiter)};
  if(env.SHOTS)env.SHOTS=resolve(env.SHOTS);
  execFileSync(process.execPath,['tests/checkout.cjs'],{cwd:dir,env,stdio:'inherit'});
  verify(dir,source);
  verify(root,source);
 }catch(error){
  console.error('Checkout retained for diagnosis at',dir);
  throw error;
 }
 git(root,'worktree','remove',dir);
 rmdirSync(temp);
 console.log(JSON.stringify({...source,automated:'pass',playerReview:'open'}));
}
try{qualify()}catch(error){
 console.error('STOP',error.message);
 process.exitCode=1;
}
