// SPDX-License-Identifier: GPL-2.0-or-later
// aMARS (docs/amars.mjs) against pMARS (docs/engine.mjs): the same wins, ties, losses and
// scores on every hill it runs, and pMARS for everything it must not run.
import assert from 'node:assert/strict';
import {readdirSync,readFileSync} from 'node:fs';
import {Engine,settings} from './engine.mjs';
import {AmarsRunner,amarsBlocker,permutationRoundsOf,separationOf} from './amars.mjs';
import {runMatch,plannedEngine,engineSummary} from './optimizer-fitness.mjs';
import {evaluateFormula,formulaTable,plainFormula,scoreFrom} from './score-formula.mjs';

const root=new URL('../warriors_public/',import.meta.url);
const collection=(name,sub='')=>{const dir=new URL(name+'/'+(sub?sub+'/':''),root);return readdirSync(dir).filter(f=>/\.red$/i.test(f)).sort().map(f=>({name:f,source:readFileSync(new URL(f,dir),'latin1')}));};
const suite=name=>JSON.parse(readFileSync(new URL(name+'/suite.benchmark.json',root),'utf8')).parameters;
async function pmars(config,sources){
 const engine=await Engine.create(config,{visual:false});
 engine.compile(sources);engine.setDebug(false);engine.setTrace(false);engine.start();
 let done=0;while(!done){done=engine.module._web_advance(100000,8);if(done<0)throw new Error('pMARS advance failed');}
 const u=engine.update(true);
 return {completed:u.completed,warriors:u.warriors.map(({wins,ties,losses,score})=>({wins,ties,losses,score}))};
}
const runner=new AmarsRunner();
const strip=r=>({completed:r.completed,warriors:r.warriors.map(({wins,ties,losses,score})=>({wins,ties,losses,score}))});
// Deterministic pair picks (a small LCG) so a failure can be reproduced.
let state=12345;const pick=list=>list[(state=(state*1103515245+12345)>>>0)%list.length];
let compared=0;
async function same(label,config,...warriors){
 const c=settings({...config,warriors:warriors.length,brief:true,verbose:false,sort:false,fixedSeries:false,assembleOnly:false});
 const sources=warriors.map(w=>w.source),names=warriors.map(w=>w.name).join(' vs ');
 const ex=await runner.run(c,sources);
 assert.ok(!ex.fallback,`${label}: aMARS fell back (${ex.fallback}) for ${names}`);
 assert.equal(ex.engine,'amars');
 assert.deepEqual(strip(ex),await pmars(c,sources),`${label}: ${names}`);
 compared++;
}
const hills=[
 ['nano exact (permutation)',{...suite('nanobm07'),permutate:true,rounds:142},collection('nanobm07'),10,()=>''],
 ['nano sampled',{...suite('nanobm07'),permutate:false,rounds:250},collection('nanobm07'),10,i=>String(10+i*7)],
 ['tiny',suite('tinybm04'),collection('tinybm04'),8,i=>String(100+i*61)],
 ['94nop (P-space size 1)',{...suite('94top50'),pspace:1},collection('94top50','HILL32'),5,i=>String(150+i*997)],
 ['standard with P-space',suite('psptop50'),collection('psptop50','HILL32'),5,i=>String(4000+i*13)],
 ['lp',suite('lp_koenigstuhl'),collection('lp_koenigstuhl','HILL32'),3,i=>String(300+i*1009)],
 ["'88 (pMARS -8)",suite('88top50'),collection('88top50','HILL32'),6,i=>String(200+i*1103)],
];
for(const [label,config,warriors,count,position] of hills){
 for(let i=0;i<count;i++){const a=pick(warriors),b=i===0?a:pick(warriors);await same(label,{...config,fixedPosition:position(i)},a,b);}
}
assert.equal(permutationRoundsOf({coreSize:80,distance:5,maxLength:5}),142);
// Large seeds wrap only for the first placement. Check the subsequent
// placements and permutation order against the site's actual pMARS build.
const seeded=collection('nanobm07').slice(0,3);
const nanoSeed={...suite('nanobm07'),permutate:false,rounds:100};
for(const fixedPosition of ['5','76','12345','1073741824']){
 await same('numeric seed '+fixedPosition,{...nanoSeed,fixedPosition},...seeded.slice(0,2));
}
const idle={name:'idle',source:';assert 1\njmp 0\n'};
const probe={name:'probe',source:';assert 1\nldp.ab #0,flag\nsne.b flag,#1\nflag dat 0,0\nmov.i flag,-8\njmp 0\n'};
for(const fixedPosition of ['1073741678','1073741824'])
 await same('seeded permutation',{...nanoSeed,fixedPosition,rounds:142,permutate:true},idle,probe);
for(const fixedPosition of ['4','1073741825','4294967301']){
 assert.throws(()=>settings({...nanoSeed,fixedPosition}),/1073741824/);
 assert.match(amarsBlocker({...nanoSeed,warriors:2,fixedPosition}),/seed/);
}
assert.equal(settings({...nanoSeed,fixedPosition:'0'}).fixedPosition,'');
assert.equal(settings({...nanoSeed,fixedPosition:'text'}).fixedPosition,'text');
const batch=await runner.pairs(nanoSeed,idle.source,[probe.source,probe.source],{positions:[76,2**30]});
for(const r of batch)assert.equal(r.engine,'amars');
const pairs=compared;

// Melee: 3 to 10 warriors with seeds, on every hill above (distance 0 too).
const melees=[
 ['nano',{...suite('nanobm07'),permutate:false,rounds:200},collection('nanobm07'),[3,4,6,10]],
 ['tiny',{...suite('tinybm04'),rounds:120},collection('tinybm04'),[3,5,8]],
 ['tiny, distance 0',{...suite('tinybm04'),distance:0,rounds:60},collection('tinybm04'),[4]],
 ['94nop',{...suite('94top50'),pspace:1,rounds:30},collection('94top50','HILL32'),[3,6]],
 ['standard with P-space',{...suite('psptop50'),rounds:30},collection('psptop50','HILL32'),[3,5]],
 ['lp',{...suite('lp_koenigstuhl'),rounds:30},collection('lp_koenigstuhl','HILL32'),[3]],
 ["'88",{...suite('88top50'),rounds:30},collection('88top50','HILL32'),[4]],
];
for(const [label,config,warriors,sizes] of melees)for(const [k,n] of sizes.entries()){
 const list=Array.from({length:n},()=>pick(warriors));
 await same(`${label} melee of ${n}`,{...config,fixedPosition:String(separationOf(config)+7+k*31)},...list);
}
// Without a seed placements are random, so only the shape is checked: each row adds up to the rounds.
{const c=settings({...suite('nanobm07'),permutate:false,warriors:5,rounds:100,fixedPosition:''}),list=collection('nanobm07').slice(0,5);
 const r=await runner.run(c,list.map(w=>w.source));assert.equal(r.engine,'amars');
 for(const w of r.warriors)assert.equal(w.wins+w.ties+w.losses,100);}
// Custom formulas, scored from aMARS's survivor counts as pMARS scores them.
for(const formula of ['10*W-S','(S==1)*W*W+(S>1&&S<W)*(W-S)%3-!S','W/S*2-(S>2)','S*S%W'])for(const n of [2,4]){
 const list=Array.from({length:n},()=>pick(collection('tinybm04')));
 await same(`formula ${formula}, ${n} warriors`,{...suite('tinybm04'),formula,rounds:50,fixedPosition:'333'},...list);
}
await same('maximum melee seed',{...nanoSeed,fixedPosition:'1073741824'},...seeded);
const melee=compared-pairs;

// Settings aMARS must leave to pMARS.
const base=settings({...suite('tinybm04'),warriors:2});
for(const [change,reason] of [[{formula:'X*2'},/formula/],[{formula:'S=2'},/formula/],[{formula:'W/(S-1)'},/formula/],[{warriors:1},/single/],[{fixedPosition:'k1'},/seed/],
 [{permutate:true,rounds:100},/permutation/],[{pspace:7},/P-space size/],[{coreSize:65536,distance:100,maxLength:100},/65535/],[{distance:10},/distance/]])
 assert.match(amarsBlocker({...base,...change})??'',reason,JSON.stringify(change));
assert.equal(amarsBlocker(base),null);
const tinyPspace=';redcode\n;name reader\nldp.ab #0, #1\nspl 0\njmp -1\nend\n';
// A permutation with P-space: one -P match, rounds in the seed's order (pMARS -P -F), P-space kept between them.
// The switcher plays an imp after a round it survived and SPL 0 after a loss (last result 0).
{const switcher={name:'switcher',source:';redcode\n;name switcher\nldp.ab #0, 1\njmz.b 3, #0\nmov 0, 1\ndat 0, 0\nspl 0\nend\n'},nanoAll=collection('nanobm07');
 for(let i=0;i<6;i++)await same('nano permutation with P-space',{...suite('nanobm07'),permutate:true,rounds:142,fixedPosition:String(5+i*13)},switcher,i===0?switcher:pick(nanoAll));
 await same('tiny permutation with P-space',{...base,permutate:true,rounds:permutationRoundsOf(base),fixedPosition:'321'},{name:'reader',source:tinyPspace},{name:'reader',source:tinyPspace});}
// Decided after assembly: P-space on a no-P-space hill, and assembly errors.
const pspaceWarrior=collection('psptop50','HILL32').find(w=>/^[^;]*\b(ldp|stp)\b/im.test(w.source));
assert.match((await runner.run(settings({...suite('94top50'),warriors:2}),[pspaceWarrior.source,pspaceWarrior.source])).fallback,/no-P-space/);
assert.equal((await runner.run(base,['mov 0, 1\nbogus 1, 2\n','mov 0, 1\n'])).fallback,'assembly');
// '88 rules: aMARS runs them; a source '88 doesn't allow goes to pMARS for its messages. The same
// source still assembles under '94 rules (the cache keeps the two apart).
assert.equal(amarsBlocker({...base,rules88:true}),null);
const postinc='mov 0, >1\njmp -1\n',legal88='dat #0, #0\n';
assert.equal((await runner.run({...base,rules88:true},[postinc,legal88])).fallback,'assembly');
assert.equal((await runner.run(base,[postinc,legal88])).engine,'amars');
// After all that the same runner still agrees with pMARS.
const tiny=collection('tinybm04');await same('tiny after fallbacks',{...suite('tinybm04'),fixedPosition:'321'},tiny[0],tiny[1]);
// The optimizer's runMatch: the same result with and without aMARS, and it says which engine ran.
const nano=collection('nanobm07'),nanoConfig=suite('nanobm07');
for(const job of [{config:nanoConfig,a:nano[3].source,b:nano[9].source,rounds:142,permutate:true},{config:nanoConfig,a:nano[5].source,b:nano[1].source,rounds:100,position:'37'}]){
 const ex=await runMatch(job),pm=await runMatch(job,{useAmars:false});
 assert.equal(ex.engine,'amars');assert.equal(pm.engine,'pmars');
 assert.deepEqual([ex.wins,ex.ties,ex.losses],[pm.wins,pm.ties,pm.losses]);
}
{const job={config:{...nanoConfig,rules88:true},a:'mov 0, 1\n',b:'mov 0, 1\n',rounds:10,position:'40'};
 const ex=await runMatch(job),pm=await runMatch(job,{useAmars:false});
 assert.equal(ex.engine,'amars');assert.equal(pm.engine,'pmars');
 assert.deepEqual([ex.wins,ex.ties,ex.losses],[pm.wins,pm.ties,pm.losses]);}
assert.deepEqual(plannedEngine(nanoConfig,{exact:true,rounds:142}),{engine:'amars',why:''});
assert.equal(plannedEngine({...nanoConfig,formula:'X'},{exact:false,rounds:250}).engine,'pmars');
assert.equal(engineSummary({amars:97,pmars:3}),'aMARS 97% · pMARS 3%');
// The formula port: pMARS's precedence, C division, 32-bit overflow and errors.
for(const [text,value] of [['1+2*3',7],['(1+2)*3',9],['7/2',3],['-7/2',-3],['-7%3',-1],['2<3==1',1],['1||0&&0',1],['!0+!5',1],['- -3',3],
 ['2147483647',2147483647],['-2147483648',-2147483648],['2147483647+1',null],['2147483648',null],['65536*32768',null],['1/0',null],['5%0',null],['(1',null],['1 2',null],['',null]])
 assert.equal(evaluateFormula(text,{W:2,S:1}),value,text);
assert.equal(plainFormula('(W*W-1)/S'),true);assert.equal(plainFormula('X+1'),false);assert.equal(plainFormula('S==1'),true);assert.equal(plainFormula('W=3'),false);
assert.deepEqual(formulaTable('(W*W-1)/S',2),[3,1]);assert.equal(scoreFrom([5,10,7],[3,1]),37);
console.log(`PASS: aMARS equals pMARS on ${compared} matches (${compared-melee} pairs: nano exact and sampled, tiny, 94nop, P-space, lp, '88; ${melee} melees of 3–10 warriors and custom formulas); settings and warriors it must not run go to pMARS.`);
