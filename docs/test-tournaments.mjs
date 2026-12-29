import assert from 'node:assert/strict';
import {pathToFileURL} from 'node:url';
import {readFile,mkdir} from 'node:fs/promises';
const {chromium}=await import(process.env.PLAYWRIGHT_MODULE?pathToFileURL(process.env.PLAYWRIGHT_MODULE).href:'playwright');
const browser=await chromium.launch({headless:true,...(process.env.BROWSER_CHANNEL?{channel:process.env.BROWSER_CHANNEL}:{})});
const page=await browser.newPage(),errors=[];page.on('pageerror',e=>errors.push(e.message));
await page.addInitScript(()=>Object.defineProperty(navigator,'hardwareConcurrency',{value:4}));
const fighterRequests=[];
page.context().on('request',request=>{
 const url=new URL(request.url());
 if(url.pathname.includes('/dist/amars/'))fighterRequests.push(url);
});
const status=page.locator('#tournamentStatus');
const complete=()=>page.waitForFunction(()=>document.querySelector('#tournamentStatus').textContent.startsWith('Complete'));
const exportRun=async()=>{const d=page.waitForEvent('download');await page.locator('#tournamentExport').click();return JSON.parse(await readFile(await (await d).path(),'utf8'));};
try {
 await page.goto(process.env.PMARS_URL||'http://127.0.0.1:8766/');
 await page.locator('#warriorFiles').setInputFiles(['Imp','Dwarf','Loop'].map((name,i)=>({name:name+'.red',mimeType:'text/plain',buffer:Buffer.from(';redcode\n;name '+name+'\n;assert 1\n'+['mov 0,1','add.ab #4,3\nmov.i 2,@2\njmp -2\ndat 0,0','jmp 0'][i]+'\n')})));
 await page.locator('#tournamentTab').click();assert(await page.locator('#coreView').isHidden());assert(await page.locator('#tournamentPanel').isVisible());
 assert(await page.locator('[data-workers=all]').isHidden());await page.locator('.t-worker-more summary').click();
 await page.locator('[data-workers=all]').click();assert.equal(await page.locator('#tournamentWorkers').inputValue(),'4');
 await page.locator('#workerSlider').focus();await page.locator('#workerSlider').press('ArrowLeft');assert.equal(await page.locator('#tournamentWorkers').inputValue(),'3');
 await page.locator('[data-workers=one]').click();assert.equal(await page.locator('#workerSlider').inputValue(),'1');
 await page.locator('#mode-round-robin').focus();await page.locator('#mode-round-robin').press('ArrowRight');assert.equal(await page.locator('#mode-benchmark').getAttribute('aria-selected'),'true');await page.locator('#mode-benchmark').press('Home');assert.equal(await page.locator('#mode-melee').getAttribute('aria-selected'),'true');await page.locator('#mode-round-robin').click();
 await page.locator('#editSettings').click();await page.locator('#cycles').fill('200');await page.locator('#permutate').check();
 await page.locator('#tournamentRounds').fill('5');await page.locator('#tournamentWorkers').fill('1');
 await page.locator('#tournamentStart').click();await complete();const first=await exportRun();
 // A permutation shorter than all positions must run on pMARS, and the status says so.
 assert.match(await status.textContent(),/ · run on pMARS \(pMARS for a permutation of fewer rounds than positions\)$/);
 assert.equal(first.results.length,3);assert.equal(first.standings.length,3);
 const {Engine}=await import('./engine.mjs');
 const job=first.plan.jobs[0],engine=await Engine.create(job.config,{visual:false,log:()=>{}});engine.compile(job.warriors.map(w=>w.source));
 let update=engine.start();while(!update.done)update=engine.advance(100000,8);
 assert.deepEqual(first.results.find(r=>r.id===0).warriors,update.warriors.map(({name,wins,ties,losses,score})=>({name,wins,ties,losses,score})));
 await page.locator('#tournamentWorkers').fill('3');await page.locator('#tournamentStart').click();await complete();const parallel=await exportRun();
 assert.deepEqual(parallel.results.sort((a,b)=>a.id-b.id),first.results.sort((a,b)=>a.id-b.id));
 assert.deepEqual(parallel.standings,first.standings);
 await page.locator('#tournamentRanking').selectOption('sd-diversity');assert.equal(await page.locator('#pushoffStandings tr').count(),3);
 assert.match(await page.locator('#pushoffLog').textContent(),/^  3 /);const pushed=await exportRun();assert.equal(pushed.pushoff.variant,'sd-diversity');assert.equal(pushed.pushoff.ranking.length,3);
 const matrix=page.waitForEvent('download');await page.locator('#tournamentExportKoen').click();assert.equal((await matrix).suggestedFilename(),'corewar-scores.zip');
 await page.locator('#tournamentRanking').selectOption('average');assert(await page.locator('#pushoffResults').isHidden());
 await page.locator('#mode-challenge').click();await page.locator('#challenger').selectOption('roster-1');
 await page.locator('#tournamentStart').click();await complete();assert.equal((await exportRun()).results.length,2);
 await page.locator('#permutate').uncheck();
 await page.locator('#mode-melee').click();await page.locator('#tournamentStart').click();await complete();assert.match(await status.textContent(),/ · run on aMARS$/);assert.equal((await exportRun()).results[0].warriors.length,3);
 // The worker must load the pinned fighter and its Wasm with the app's cache key.
 const release=await page.locator('script[type=module]').evaluate(e=>new URL(e.src).searchParams.get('v'));
 for(const asset of ['fighter-client.mjs','amars.wasm']){
  const requests=fighterRequests.filter(url=>url.pathname.endsWith('/dist/amars/'+asset));
  assert(requests.length>0,asset+' was never requested');
  assert(requests.every(url=>url.searchParams.get('v')===release),asset+' has a stale version');
 }
 // A suite of the selected warriors, made and named in Tools › Benchmarks, then run from there.
 await page.locator('#toolsTab').click();await page.locator('.tools-nav-item[data-tool="benchmarks"]').click();await page.locator('#bmNewSuite').click();
 assert.match(await page.locator('#bmListStatus').textContent(),/Created “New suite” with 3 warriors/);assert(await page.locator('#bmName').evaluate(e=>e===document.activeElement));
 await page.locator('#bmName').fill('My suite');await page.locator('#bmName').press('Enter');
 assert.deepEqual(JSON.parse(await page.locator('#bmDescriptor').inputValue()).warriors,['Imp.red','Dwarf.red','Loop.red']);
 await page.locator('#bmUse').click();assert.equal(await page.locator('#mode-benchmark').getAttribute('aria-selected'),'true');assert.equal(await page.locator('#benchmarkSuite option:checked').textContent(),'My suite');
 await page.locator('.include-warrior').nth(1).uncheck();await page.locator('.include-warrior').nth(2).uncheck();
 await page.locator('#tournamentStart').click();await complete();const bench=await exportRun();assert.match(await status.textContent(),/ · run on aMARS$/);assert.equal(bench.results.length,2);assert.equal(bench.standings.length,1);
 // Restore three entrants and exercise pause at matchup boundaries.
 await page.locator('.include-warrior').nth(1).check();await page.locator('.include-warrior').nth(2).check();
 await page.locator('#mode-round-robin').click();await page.locator('#cycles').fill('10000');await page.locator('#tournamentRounds').fill('1000');await page.locator('#tournamentWorkers').fill('1');
 await page.locator('#tournamentStart').click();await page.locator('#tournamentPause').click();assert(await page.locator('#workerSlider').isDisabled());
 await page.waitForFunction(()=>document.querySelector('#tournamentStatus').textContent.startsWith('Paused'));
 const paused=await exportRun();assert.equal(paused.results.length,1);
 await page.locator('#tournamentPause').click();await complete();
 await page.locator('#tournamentRounds').fill('100000');await page.locator('#tournamentStart').click();await page.locator('#tournamentCancel').click();assert.match(await status.textContent(),/^Cancelled/);
 // A warrior that does not assemble is left out with a warning; the others still fight.
 await page.locator('#warriorFiles').setInputFiles({name:'bad.red',mimeType:'text/plain',buffer:Buffer.from('invalid opcode')});
 await page.waitForFunction(()=>document.querySelectorAll('.include-warrior').length===4);
 await page.locator('#tournamentRounds').fill('1');await page.locator('#tournamentStart').click();await complete();
 const exclusions=page.locator('#tournamentExclusions');assert(await exclusions.isVisible());
 const warning=await exclusions.textContent();assert.match(warning,/1 warrior left out of this tournament/);assert.match(warning,/Warrior 4: /);assert.match(warning,/no instructions/);
 const leftOut=await exportRun();assert.equal(leftOut.excluded.length,1);assert.equal(leftOut.standings.length,3);assert.equal(leftOut.results.length,3,'the three pairs without it');
 assert.equal(leftOut.skipped.length,3,'its three matchups skipped');
 assert(!(await page.locator('#tournamentExportKoen').isDisabled()),'the score matrix of the three that fought');
 // A melee is fought again without it.
 await page.locator('#mode-melee').click();await page.locator('#tournamentStart').click();await complete();
 assert.match(await exclusions.textContent(),/left out of this melee.*fought without it/);
 const melee=await exportRun();assert.equal(melee.results.length,1);assert.equal(melee.results[0].warriors.length,3);assert.equal(melee.standings.length,3);
 await page.locator('#mode-round-robin').click();
 assert.deepEqual(errors,[]);
 await page.locator('.remove-warrior').last().click();
 await page.locator('#tournamentRounds').fill('5');await page.locator('#tournamentStart').click();await complete();
 await mkdir('docs/test-output',{recursive:true});await page.screenshot({path:'docs/test-output/tournaments-desktop.png',fullPage:true});
 await page.setViewportSize({width:390,height:844});assert(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth));
 await page.screenshot({path:'docs/test-output/tournaments-mobile.png',fullPage:true});
 console.log('PASS: four modes, session suites, serial/parallel parity, pause/resume, cancel, errors and mobile layout.');
}finally{await browser.close();}
