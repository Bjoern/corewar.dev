import {defaults,settings} from './settings.mjs?v=bd68579c2c000dd9';
import {presets} from './presets.mjs?v=bd68579c2c000dd9';
const $ = id=>document.getElementById(id);
const numbers = [['coreSize','-s Core size',80,65536],['cycles','-c Cycles per warrior',1,10000000],
 ['tasks','-p Processes',1,65536],['maxLength','-l Maximum length',1,1000],
 ['distance','-d Minimum distance (0 = length)',0,65536],['pspace','-S P-space (0 = automatic)',0,65536]];
const flags = [['brief','-b Brief'],['verbose','-V Verbose assembly'],['koth','-k KotH output'],
 ['rules88',"-8 ICWS ’88"],['fixedSeries','-f Fixed series'],['sort','-o Sort results'],
 ['permutate','-P Permutate positions'],['assembleOnly','-A Assemble only'],
 ['noPspace','No P-space instructions (94nop hill)']];
const keys = [...numbers.map(x=>x[0]),'rounds',...flags.map(x=>x[0]),'fixedPosition','formula'];
// extra fills in what the fields do not set (the warrior count); overrides replace field values.
export function readSettings(extra={},overrides={}) {
 const result={...extra};
 for(const key of keys) {
  const el=$(key);
  result[key]=el.type==='checkbox'?el.checked:el.type==='number'?Number(el.value):el.value;
 }
 return settings({...result,...overrides});
}
// Raw field values for the saved workspace; readSettings still validates them before a run.
export function settingsSnapshot() {
 const values={};
 for(const key of keys) values[key]=$(key).type==='checkbox'?$(key).checked:$(key).value;
 return {preset:$('preset').value,values};
}
export function applySettingsSnapshot(snapshot) {
 if(presets.some(p=>p.id===snapshot.preset)){$('preset').value=snapshot.preset;$('preset').onchange();}
 let changed=false;
 for(const key of keys) {
  const value=snapshot.values[key],el=$(key);
  if(el.type==='checkbox'?typeof value!=='boolean':typeof value!=='string' && typeof value!=='number')continue;
  if(el.type==='checkbox'){changed||=el.checked!==value;el.checked=value;}
  else {changed||=el.value!==String(value);el.value=String(value);}
 }
 if(changed || !presets.some(p=>p.id===snapshot.preset)){$('preset').value='custom';$('presetSource').replaceChildren();}
 refreshSummary();
}
export function refreshSummary() {
 $('settingsSummary').textContent = `Core ${$('coreSize').value} · cycles ${$('cycles').value} · processes ${$('tasks').value} · length ${$('maxLength').value} · ${$('rules88').checked?'ICWS ’88':'ICWS ’94'}`;
}
export function setupSettings(changed) {
 const form=$('settingsFields');
 for(const [id,title,min,max] of numbers) {
  const label=document.createElement('label');label.textContent=title+' ';
  const input=document.createElement('input'); Object.assign(input,{id,type:'number',min,max,value:defaults[id]});
  label.append(input);form.append(label);
 }
 for(const [id,title] of flags) {
  const label=document.createElement('label'),input=document.createElement('input');
  Object.assign(input,{id,type:'checkbox',checked:!!defaults[id]});label.append(input,' '+title);form.append(label);
 }
 for(const [id,title] of [['fixedPosition','-F Placement seed'],['formula','-= Score formula']]) {
  const label=document.createElement('label');label.textContent=title+' ';
  const input=document.createElement('input');Object.assign(input,{id,type:'text',value:defaults[id]});input.maxLength=256;
  if(id==='fixedPosition')input.title='Use 0 or leave blank for random placement, a number from the minimum separation through 1073741824, or a text seed for pMARS.';
  label.append(input);form.append(label);
 }
 $('preset').replaceChildren(new Option('Custom settings','custom'),...presets.map(p=>new Option(p.name,p.id)));
 for(const key of keys) $(key).addEventListener('input',()=>{$('preset').value='custom';$('presetSource').replaceChildren();refreshSummary();changed();});
 $('fixedPosition').addEventListener('input',()=>{if($('fixedPosition').value)$('fixedSeries').checked=false;});
 $('preset').onchange=()=>{
  const preset=presets.find(p=>p.id===$('preset').value);if(!preset)return;
  const values={...defaults,noPspace:false,fixedSeries:false,...preset.values};
  for(const key of keys) {if($(key).type==='checkbox')$(key).checked=!!values[key];else $(key).value=values[key];}
  $('presetSource').replaceChildren();
  for(const [index,file] of preset.files.entries()) {
   if(index) $('presetSource').append(' / ');
   const a=document.createElement('a');a.href='./config/'+file;a.target='_blank';a.rel='noopener';a.textContent=file;
   $('presetSource').append(a);
  }
  if(preset.note) $('presetSource').append(' · '+preset.note);
  refreshSummary();changed();
 };
 $('editSettings').onclick=()=>{
  const panel=$('settingsDetails');panel.hidden=!panel.hidden;
  $('editSettings').setAttribute('aria-expanded',String(!panel.hidden));
  $('editSettings').setAttribute('aria-label',(panel.hidden?'Expand':'Collapse')+' match settings');
  $('settingsArrow').textContent=panel.hidden?'▸':'▾';
 };

 $('preset').value='94';$('preset').onchange();
}
