
const app = document.getElementById('app');
const list = document.getElementById('list');
const create = document.getElementById('create');
const createForm = document.getElementById('createForm');
const cancelCreate = document.getElementById('cancelCreate');
const toasts = document.getElementById('toasts');
const appearance = document.getElementById('appearance');
const appearancePresets = document.getElementById('appearancePresets');
const saveAppearanceBtn = document.getElementById('saveAppearance');
const cancelAppearanceBtn = document.getElementById('cancelAppearance');
const spawns = document.getElementById('spawns');
const spawnList = document.getElementById('spawnList');
const cancelSpawns = document.getElementById('cancelSpawns');
let characters = [];
let maxChars = 3;
let currentAppearanceCharId = null;
let currentAppearanceGender = 'male';
let selectedPreset = null;
let ranks = { medic:['Medic'], cop:['Cadet','Officer','Sergeant','Lieutenant','Captain','Commander','Chief of Police'], civ:['Civilian'] };

function postNUI(action, data={}){ fetch(`https://${GetParentResourceName()}/${action}`,{ method:'POST', headers:{'Content-Type':'application/json; charset=UTF-8'}, body:JSON.stringify(data) }).catch(()=>{}); }
function toast(success, message){ const d=document.createElement('div'); d.className='toast'+(success?'':' err'); d.innerText=message|| (success?'OK':'Error'); toasts.appendChild(d); setTimeout(()=>d.remove(),3500); }
function showSelection(){ list.classList.remove('hidden'); create.classList.add('hidden'); appearance.classList.add('hidden'); spawns.classList.add('hidden'); postNUI('uiMode',{mode:'selection'}); }
function showCreate(){ list.classList.add('hidden'); create.classList.remove('hidden'); appearance.classList.add('hidden'); spawns.classList.add('hidden'); postNUI('uiMode',{mode:'create'}); }
function showAppearance(){ list.classList.add('hidden'); create.classList.add('hidden'); appearance.classList.remove('hidden'); spawns.classList.add('hidden'); postNUI('uiMode',{mode:'appearance'}); }
function showSpawns(){ list.classList.add('hidden'); create.classList.add('hidden'); appearance.classList.add('hidden'); spawns.classList.remove('hidden'); postNUI('uiMode',{mode:'selection'}); }

function jobTitle(job, rank){ job=Number(job)||0; rank=Number(rank)||0; if(job===2){const a=ranks.cop||[];return a[rank]||a[0]||'Police';} if(job===1){const a=ranks.medic||[];return a[rank]||a[0]||'Medic';} return 'Civilian'; }

function renderList(){ list.innerHTML=''; const used=characters.length; characters.sort((a,b)=> (a.slot||0)-(b.slot||0)).forEach((c)=>{
  const row=document.createElement('div'); row.className='slot job-'+(Number(c.job)||0);
  row.onclick=()=>{ postNUI('previewCharacter',{ appearance:c.appearance||null, gender:c.gender||'male' }); };
  const left=document.createElement('div');
  const title=document.createElement('div'); title.className='name'; title.innerText=`${c.first_name} ${c.last_name}`;
  const jobLine=document.createElement('div'); jobLine.className='jobline'; jobLine.innerText=`${jobTitle(Number(c.job)||0, Number(c.rank)||0)} ${c.first_name} ${c.last_name}`;
  const meta=document.createElement('div'); meta.className='meta'; meta.innerText=`Slot ${c.slot} • ${c.gender||'N/A'} ${c.dob?('• DOB: '+c.dob):''}`;
  left.appendChild(title); left.appendChild(jobLine); left.appendChild(meta);
  const right=document.createElement('div'); const sel=document.createElement('button'); sel.className='primary'; sel.innerText='Select'; sel.onclick=(ev)=>{ ev.stopPropagation(); postNUI('selectCharacter',{id:c.id}); };
  right.appendChild(sel); row.appendChild(left); row.appendChild(right); list.appendChild(row);
});
  if(used<maxChars){ const row=document.createElement('div'); row.className='slot job-0'; const left=document.createElement('div'); left.innerHTML='<div class="name">Empty Slot</div><div class="meta">You can create a new character.</div>'; const right=document.createElement('div'); const btn=document.createElement('button'); btn.className='primary'; btn.innerText='Create New'; btn.onclick=()=>showCreate(); right.appendChild(btn); row.appendChild(left); row.appendChild(right); list.appendChild(row); }
}

const PRESETS={};

window.addEventListener('message',(e)=>{ const data=e.data||{}; if(data.action==='open'){ app.classList.remove('hidden'); } else if(data.action==='close'){ app.classList.add('hidden'); list.classList.add('hidden'); create.classList.add('hidden'); appearance.classList.add('hidden'); spawns.classList.add('hidden'); } else if(data.action==='populate'){ characters=data.characters||[]; renderList(); if(!characters||characters.length===0) showCreate(); else showSelection(); } else if(data.action==='toast'){ toast(data.success, data.message); } else if(data.action==='openAppearance'){ /* stub: appearance open is handled by client */ } else if(data.action==='openSpawns'){ const arr=data.spawns||[]; const spawnList=document.getElementById('spawnList'); spawnList.innerHTML=''; arr.forEach(s=>{ const row=document.createElement('div'); row.className='spawn-card'; const label=document.createElement('div'); label.className='label'; label.innerText=s.label||'Spawn'; const go=document.createElement('button'); go.className='primary'; go.innerText='Spawn Here'; go.onclick=()=>postNUI('chooseSpawn',{ x:s.x,y:s.y,z:s.z,heading:s.heading||0 }); row.appendChild(label); row.appendChild(go); spawnList.appendChild(row); }); showSpawns(); } });

createForm.addEventListener('submit',(ev)=>{ ev.preventDefault(); const first_name=document.getElementById('first_name').value.trim(); const last_name=document.getElementById('last_name').value.trim(); const gender=document.getElementById('gender').value; const dob=document.getElementById('dob').value||null; if(first_name.length<2||last_name.length<2) return toast(false,'Names must be at least 2 characters.'); postNUI('createCharacter',{ first_name,last_name,gender,dob }); create.classList.add('hidden'); });

let dragging=false; let lastX=0; document.addEventListener('mousedown',e=>{ if(e.button!==0) return; dragging=true; lastX=e.clientX; }); document.addEventListener('mousemove',e=>{ if(!dragging) return; const dx=e.clientX-lastX; lastX=e.clientX; postNUI('cameraDrag',{ dx }); }); document.addEventListener('mouseup',()=>{ dragging=false; }); document.addEventListener('wheel',e=>{ e.preventDefault(); const delta=(e.deltaY<0)?1:-1; postNUI('cameraZoom',{ delta }); },{passive:false});

cancelCreate.addEventListener('click',()=>showSelection());
cancelSpawns.addEventListener('click',()=>showSelection());

window.addEventListener('DOMContentLoaded',()=>postNUI('uiReady',{}));
