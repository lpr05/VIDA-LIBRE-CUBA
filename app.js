import { createClient } from 'https://esm.sh/@supabase/supabase-js@2.57.4';
import * as THREE from 'https://esm.sh/three@0.160.0';
import { GLTFLoader } from 'https://esm.sh/three@0.160.0/examples/jsm/loaders/GLTFLoader.js';

const SUPABASE_URL = 'https://ruicqndgfcegzatdxltj.supabase.co';
const SUPABASE_PUBLISHABLE_KEY = 'sb_publishable_6ahOvD8scPj6aZ2pzIBtJQ_asOBJ_o9';
const supabase = createClient(SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY, {
  auth: { autoRefreshToken: true, persistSession: true, detectSessionInUrl: true }
});

const $ = (id) => document.getElementById(id);
const screens = ['welcome','character','game'];
let user = null;
let character = null;
let save = { world_day: 1, world_time_minutes: 480, world_state: { power: true, actions: 0 } };
let isSignUp = true;
let saveTimer = null;

function showScreen(name) {
  screens.forEach(id => $(id).classList.toggle('hidden', id !== name));
}
function toast(message) {
  const el = $('toast'); el.textContent = message; el.classList.add('show');
  clearTimeout(toast.timer); toast.timer = setTimeout(() => el.classList.remove('show'), 3000);
}
function formatMoney(value) { return new Intl.NumberFormat('es-CU').format(value || 0); }
function updateAuthMode() {
  $('authTitle').textContent = isSignUp ? 'Comienza tu vida' : 'Qué bueno verte';
  $('authHint').textContent = isSignUp ? 'Crea tu cuenta para guardar tu historia.' : 'Entra para continuar tu partida.';
  $('authSubmit').innerHTML = isSignUp ? 'Crear cuenta <span>→</span>' : 'Iniciar sesión <span>→</span>';
  $('authSwitch').innerHTML = isSignUp ? '¿Ya tienes cuenta? <button id="toggleAuth" type="button">Inicia sesión</button>' : '¿Todavía no tienes cuenta? <button id="toggleAuth" type="button">Crear cuenta</button>';
  $('toggleAuth').addEventListener('click', () => { isSignUp = !isSignUp; updateAuthMode(); });
}
$('toggleAuth').addEventListener('click', () => { isSignUp = !isSignUp; updateAuthMode(); });

$('authForm').addEventListener('submit', async (event) => {
  event.preventDefault();
  const email = $('email').value.trim();
  const password = $('password').value;
  const button = $('authSubmit'); button.disabled = true; button.textContent = 'Conectando…';
  try {
    const result = isSignUp
      ? await supabase.auth.signUp({ email, password })
      : await supabase.auth.signInWithPassword({ email, password });
    if (result.error) throw result.error;
    if (isSignUp && !result.data.session) {
      toast('Cuenta creada. Revisa tu correo para confirmar y luego inicia sesión.');
      isSignUp = false; updateAuthMode(); return;
    }
    user = result.data.user;
    await enterGame();
  } catch (error) { toast(error.message || 'No se pudo completar el acceso.'); }
  finally { button.disabled = false; updateAuthMode(); }
});

async function enterGame() {
  const { data, error } = await supabase.from('game_characters').select('*').eq('owner_id', user.id).order('created_at', { ascending: true }).limit(1).maybeSingle();
  if (error) throw error;
  if (!data) { showScreen('character'); return; }
  character = data;
  await loadSave();
  renderGame();
  showScreen('game');
}
$('characterForm').addEventListener('submit', async (event) => {
  event.preventDefault();
  const button = event.submitter; button.disabled = true; button.textContent = 'Creando tu historia…';
  try {
    const payload = {
      owner_id: user.id,
      character_name: $('characterName').value.trim(),
      age_years: 18,
      gender: $('gender').value,
      home_region: $('region').value,
      current_location: $('region').value,
      money_cup: 0,
      health: 100,
      energy: 100,
      life_status: 'alive'
    };
    const { data, error } = await supabase.from('game_characters').insert(payload).select().single();
    if (error) throw error;
    character = data;
    save = { world_day: 1, world_time_minutes: 480, world_state: { power: true, actions: 0 } };
    await persistSave();
    renderGame(); showScreen('game'); toast('¡Tu vida en Cuba acaba de comenzar!');
  } catch (error) { toast(error.message || 'No se pudo crear el personaje.'); }
  finally { button.disabled = false; button.textContent = 'Crear mi personaje →'; }
});

async function loadSave() {
  const { data, error } = await supabase.from('game_saves').select('*').eq('character_id', character.id).eq('owner_id', user.id).eq('save_slot', 1).maybeSingle();
  if (error) throw error;
  if (data) save = { ...data, world_state: data.world_state || {} };
}
async function persistSave() {
  const payload = {
    character_id: character.id, owner_id: user.id, save_slot: 1,
    world_day: save.world_day, world_time_minutes: save.world_time_minutes,
    world_state: save.world_state, save_version: 1, updated_at: new Date().toISOString()
  };
  const { error } = await supabase.from('game_saves').upsert(payload, { onConflict: 'character_id,save_slot' });
  if (error) throw error;
  $('gameMessage').textContent = 'Partida guardada en la nube · ' + new Date().toLocaleTimeString('es-CU', {hour:'2-digit',minute:'2-digit'});
}
function renderGame() {
  $('playerName').textContent = character.character_name;
  $('playerMeta').textContent = character.age_years + ' años · ' + (character.home_region || 'Cuba');
  $('ageStat').textContent = character.age_years;
  $('moneyStat').textContent = formatMoney(character.money_cup);
  $('healthStat').textContent = (character.health ?? 100) + '%';
  $('energyStat').textContent = (character.energy ?? 100) + '%';
  $('locationLabel').textContent = character.current_location || character.home_region || 'Cuba';
  const minutes = save.world_time_minutes || 480;
  $('clock').textContent = 'DÍA ' + (save.world_day || 1) + ' · ' + String(Math.floor(minutes/60)%24).padStart(2,'0') + ':' + String(minutes%60).padStart(2,'0');
  $('powerState').textContent = save.world_state.power ? 'Servicio disponible' : 'Apagón';
  $('worldHeadline').textContent = save.world_state.headline || 'Un nuevo día comienza.';
  $('worldDescription').textContent = save.world_state.description || 'La ciudad despierta. Hay mucho por hacer y tu historia apenas comienza.';
}
function advanceTime(minutes) {
  save.world_time_minutes += minutes;
  while (save.world_time_minutes >= 1440) { save.world_time_minutes -= 1440; save.world_day += 1; }
  const outage = ((save.world_day * 37 + Math.floor(save.world_time_minutes/60) * 13) % 100) < 38;
  save.world_state.power = !outage;
}
async function updateCharacter(changes) {
  const { data, error } = await supabase.from('game_characters').update(changes).eq('id', character.id).eq('owner_id', user.id).select().single();
  if (error) throw error;
  character = data;
}
async function doAction(action) {
  const buttons = [...document.querySelectorAll('.action-card')]; buttons.forEach(b => b.disabled = true);
  try {
    let message = '';
    const world = { headline: '', description: '' };
    if (action === 'work') {
      const earned = 350;
      await updateCharacter({ money_cup: (character.money_cup || 0) + earned, energy: Math.max(0,(character.energy ?? 100)-18) });
      advanceTime(300);
      message = 'Terminaste una jornada de trabajo y ganaste ' + earned + ' CUP.';
      world.headline = 'Un día de trabajo.';
      world.description = 'Has ganado dinero, pero el cansancio se nota. Tendrás que administrar tus fuerzas.';
    } else if (action === 'rest') {
      await updateCharacter({ energy: Math.min(100,(character.energy ?? 100)+35), health: Math.min(100,(character.health ?? 100)+3) });
      advanceTime(180);
      message = 'Has descansado y recuperado fuerzas.';
      world.headline = 'Un rato de descanso.';
      world.description = 'Poco a poco recuperas energía. Mañana será otro día.';
    } else if (action === 'explore') {
      await updateCharacter({ energy: Math.max(0,(character.energy ?? 100)-8) });
      advanceTime(90);
      message = 'Has recorrido tu zona y conocido un poco más el barrio.';
      world.headline = 'La calle tiene sus historias.';
      world.description = 'Entre vecinos, colas y conversaciones, vas descubriendo cómo se mueve tu comunidad.';
    } else if (action === 'shop') {
      if ((character.money_cup || 0) < 100) { toast('Necesitas al menos 100 CUP para comprar algo.'); return; }
      await updateCharacter({ money_cup: character.money_cup - 100 });
      advanceTime(45);
      message = 'Compraste algunos productos básicos por 100 CUP.';
      world.headline = 'Una vuelta por la bodega.';
      world.description = 'No siempre hay de todo, pero hoy lograste resolver algunas cosas.';
    }
    save.world_state = { ...save.world_state, ...world, actions: (save.world_state.actions || 0) + 1 };
    renderGame();
    $('gameMessage').textContent = message + ' Guardando…';
    await persistSave();
    toast(message);
  } catch (error) { toast(error.message || 'No se pudo guardar la acción.'); }
  finally { buttons.forEach(b => b.disabled = false); }
}
document.querySelectorAll('.action-card').forEach(button => button.addEventListener('click', () => doAction(button.dataset.action)));
$('saveNow').addEventListener('click', async () => { try { await persistSave(); toast('Partida guardada.'); } catch (e) { toast(e.message); } });
$('signOut').addEventListener('click', async () => { await supabase.auth.signOut(); user = null; character = null; showScreen('welcome'); });
supabase.auth.onAuthStateChange((_event, session) => {
  if (session?.user && !user) { user = session.user; enterGame().catch(e => toast(e.message)); }
});
const { data: sessionData } = await supabase.auth.getSession();
if (sessionData.session?.user) { user = sessionData.session.user; try { await enterGame(); } catch (e) { toast(e.message); } }


// --- Mundo 3D: calle cubana y personaje humano animado ---
let scene3D, camera3D, renderer3D, avatar3D, avatarMixer, avatarActions = [];
let moveVector = { x: 0, y: 0 }, isRunning = false, isJumping = false;
let worldFrame = 0, worldReady = false, lookPointer = null, lookLastX = 0;
const worldKeys = new Set();
function makeBuilding(x,z,w,d,h,color,seed=0){
  const body = new THREE.Mesh(new THREE.BoxGeometry(w,h,d),new THREE.MeshStandardMaterial({color,roughness:.92}));
  body.position.set(x,h/2,z); scene3D.add(body);
  const roof = new THREE.Mesh(new THREE.BoxGeometry(w+.12,.18,d+.12),new THREE.MeshStandardMaterial({color:0x8b7965}));
  roof.position.set(x,h+.08,z);scene3D.add(roof);
  const cols = Math.max(2,Math.floor(w/.85));
  for(let i=0;i<cols;i++) for(let y=1.15;y<h-.45;y+=1.35){
    const win = new THREE.Mesh(new THREE.BoxGeometry(.34,.48,.035),new THREE.MeshStandardMaterial({color:0x243c40,roughness:.5}));
    win.position.set(x-w/2+.48+i*(w-.85)/Math.max(1,cols-1),y,z-d/2-.022);scene3D.add(win);
    const frame = new THREE.Mesh(new THREE.BoxGeometry(.4,.54,.045),new THREE.MeshStandardMaterial({color:0xe0cda9}));
    frame.position.copy(win.position);frame.position.z-=.025;scene3D.add(frame);
  }
}
function createStreet(){
  const ground = new THREE.Mesh(new THREE.PlaneGeometry(100,100),new THREE.MeshStandardMaterial({color:0xb7a98d,roughness:1}));ground.rotation.x=-Math.PI/2;ground.position.y=-.06;scene3D.add(ground);
  const road = new THREE.Mesh(new THREE.PlaneGeometry(12,100),new THREE.MeshStandardMaterial({color:0x444b4a,roughness:1}));road.rotation.x=-Math.PI/2;road.position.set(0,0,0);scene3D.add(road);
  for(let z=-45;z<45;z+=5){const line=new THREE.Mesh(new THREE.BoxGeometry(.12,.025,2.3),new THREE.MeshStandardMaterial({color:0xd9d0b5}));line.position.set(0,.02,z);scene3D.add(line);}
  const colors=[0xd6b48a,0xc6c1a6,0xb6a1a0,0xd8c6a1,0x9eafa0,0xd3b77d];
  for(let z=-30;z<=30;z+=12){makeBuilding(-10,z,7,8,7+(z%3+3),colors[(z+30)/12%colors.length|0]);makeBuilding(10,z+4,7,8,7,colors[((z+42)/12|0)%colors.length]);}
  // Palmeras y farolas
  for(let z=-25;z<30;z+=13){const trunk=new THREE.Mesh(new THREE.CylinderGeometry(.13,.2,3.2,7),new THREE.MeshStandardMaterial({color:0x73543a}));trunk.position.set(-5.3,1.6,z);scene3D.add(trunk);for(let a=0;a<7;a++){const leaf=new THREE.Mesh(new THREE.ConeGeometry(.22,2.2,5),new THREE.MeshStandardMaterial({color:0x3f7048}));leaf.position.set(-5.3+Math.cos(a)*.8,3.25,z+Math.sin(a)*.8);leaf.rotation.z=Math.cos(a)*.7;leaf.rotation.x=Math.sin(a)*.7;scene3D.add(leaf);}}
  // Chevrolet clásico de época
  const car=new THREE.Group();const paint=new THREE.MeshStandardMaterial({color:0x245b83,metalness:.45,roughness:.35});
  const lower=new THREE.Mesh(new THREE.BoxGeometry(2.1,.65,4.2),paint);lower.position.y=.72;car.add(lower);
  const cabin=new THREE.Mesh(new THREE.BoxGeometry(1.8,.7,2.1),new THREE.MeshStandardMaterial({color:0x9cb9c2,metalness:.2,roughness:.25}));cabin.position.set(0,1.35,-.25);car.add(cabin);
  for(const x of [-1,1])for(const z of [-1.35,1.35]){const wheel=new THREE.Mesh(new THREE.CylinderGeometry(.38,.38,.2,16),new THREE.MeshStandardMaterial({color:0x171a1a}));wheel.rotation.z=Math.PI/2;wheel.position.set(x, .42,z);car.add(wheel);}
  car.position.set(3.4,0,5);scene3D.add(car);
}
function makeFallbackHuman(){
  const root=new THREE.Group();const skin=new THREE.MeshStandardMaterial({color:0x9b684d,roughness:.85}),shirt=new THREE.MeshStandardMaterial({color:0xe4e0d4,roughness:.9}),pants=new THREE.MeshStandardMaterial({color:0x263d4c,roughness:.9}),shoes=new THREE.MeshStandardMaterial({color:0x252525});
  const torso=new THREE.Mesh(new THREE.CapsuleGeometry(.27,.62,5,10),shirt);torso.position.y=1.28;root.add(torso);
  const head=new THREE.Mesh(new THREE.SphereGeometry(.22,18,14),skin);head.scale.set(.86,1.13,.9);head.position.y=2.02;root.add(head);
  const hair=new THREE.Mesh(new THREE.SphereGeometry(.225,16,10),new THREE.MeshStandardMaterial({color:0x201a17}));hair.scale.set(.9,.55,.95);hair.position.set(0,2.17,0);root.add(hair);
  const limbs=[];
  for(const side of [-1,1]){
    const arm=new THREE.Mesh(new THREE.CapsuleGeometry(.095,.48,4,8),shirt);arm.position.set(side*.37,1.35,0);root.add(arm);limbs.push({mesh:arm,phase:side===-1?0:Math.PI,kind:'arm'});
    const leg=new THREE.Mesh(new THREE.CapsuleGeometry(.13,.55,4,8),pants);leg.position.set(side*.15,.55,0);root.add(leg);limbs.push({mesh:leg,phase:side===-1?Math.PI:0,kind:'leg'});
    const shoe=new THREE.Mesh(new THREE.BoxGeometry(.24,.12,.4),shoes);shoe.position.set(side*.15,.12,-.07);root.add(shoe);
  }
  root.userData.limbs=limbs;root.position.set(0,0,3);scene3D.add(root);return root;
}
async function init3DWorld(){
  const host=$('world3d');if(!host||worldReady)return;
  try{
    scene3D=new THREE.Scene();scene3D.background=new THREE.Color(0x9dbcc0);scene3D.fog=new THREE.Fog(0x9dbcc0,24,70);
    camera3D=new THREE.PerspectiveCamera(58,host.clientWidth/host.clientHeight,.1,120);
    renderer3D=new THREE.WebGLRenderer({antialias:true,alpha:false});renderer3D.setPixelRatio(Math.min(devicePixelRatio,1.6));renderer3D.setSize(host.clientWidth,host.clientHeight);renderer3D.shadowMap.enabled=true;renderer3D.outputColorSpace=THREE.SRGBColorSpace;host.appendChild(renderer3D.domElement);
    scene3D.add(new THREE.HemisphereLight(0xe4f1f0,0x79634a,2));
    const sun=new THREE.DirectionalLight(0xffe1b1,2.2);sun.position.set(-8,18,8);sun.castShadow=true;scene3D.add(sun);
    createStreet();
    // Cargamos un modelo humano 3D animado; si la red no lo permite, se usa un humano articulado de reserva.
    avatar3D=makeFallbackHuman();
    try{
      const loader=new GLTFLoader();
      const gltf=await loader.loadAsync('https://raw.githubusercontent.com/KhronosGroup/glTF-Sample-Assets/main/Models/CesiumMan/glTF-Binary/CesiumMan.glb');
      scene3D.remove(avatar3D);avatar3D=gltf.scene;avatar3D.scale.setScalar(1.05);avatar3D.position.set(0,0,3);scene3D.add(avatar3D);
      avatarMixer=new THREE.AnimationMixer(avatar3D);gltf.animations.forEach(clip=>{const a=avatarMixer.clipAction(clip);avatarActions.push(a);});if(avatarActions[0])avatarActions[0].play();
    }catch(e){console.warn('Modelo humano externo no disponible; se mantiene el personaje articulado.',e);}
    camera3D.position.set(0,3.4,8.5);camera3D.lookAt(0,1,2);
    const loading=$('world3dLoading');if(loading)loading.remove();
    setupWorldControls();worldReady=true;animateWorld();
  }catch(error){console.error(error);const loading=$('world3dLoading');if(loading)loading.textContent='No se pudo iniciar el mundo 3D. Comprueba la conexión y vuelve a entrar.';}
}
function setupWorldControls(){
  const pad=$('joystick'),knob=$('joystickKnob');let active=false;
  const update=(e)=>{const r=pad.getBoundingClientRect(),dx=e.clientX-(r.left+r.width/2),dy=e.clientY-(r.top+r.height/2),max=23,len=Math.hypot(dx,dy)||1,k=Math.min(1,max/len);moveVector={x:dx*k/max,y:dy*k/max};knob.style.transform=`translate(${moveVector.x*22}px,${moveVector.y*22}px)`;};
  pad.addEventListener('pointerdown',e=>{active=true;pad.setPointerCapture(e.pointerId);update(e);});
  pad.addEventListener('pointermove',e=>{if(active)update(e);});
  const end=()=>{active=false;moveVector={x:0,y:0};knob.style.transform='';};pad.addEventListener('pointerup',end);pad.addEventListener('pointercancel',end);
  const runButton=$('runToggle');if(runButton)runButton.addEventListener('click',()=>{isRunning=!isRunning;runButton.classList.toggle('active',isRunning);runButton.textContent=isRunning?'Caminar':'Correr';});
  const jumpButton=$('jumpButton');if(jumpButton)jumpButton.addEventListener('click',()=>{if(!isJumping){isJumping=true;setTimeout(()=>isJumping=false,550);}});
  renderer3D.domElement.addEventListener('pointerdown',e=>{lookPointer=e.pointerId;lookLastX=e.clientX;});
  renderer3D.domElement.addEventListener('pointermove',e=>{if(lookPointer===e.pointerId){const dx=e.clientX-lookLastX;lookLastX=e.clientX;camera3D.position.x=Math.max(-5,Math.min(5,camera3D.position.x-dx*.018));}});
  renderer3D.domElement.addEventListener('pointerup',()=>lookPointer=null);
  window.addEventListener('keydown',e=>{worldKeys.add(e.key.toLowerCase());});window.addEventListener('keyup',e=>worldKeys.delete(e.key.toLowerCase()));
}
function animateWorld(){
  requestAnimationFrame(animateWorld);if(!renderer3D)return;worldFrame+=.016;
  const moving=Math.abs(moveVector.x)+Math.abs(moveVector.y)>0.12||worldKeys.has('w')||worldKeys.has('arrowup')||worldKeys.has('s')||worldKeys.has('arrowdown')||worldKeys.has('a')||worldKeys.has('d');
  const speed=isRunning?.105:.055;let dx=moveVector.x,dz=moveVector.y;
  if(worldKeys.has('w')||worldKeys.has('arrowup'))dz=-1;if(worldKeys.has('s')||worldKeys.has('arrowdown'))dz=1;if(worldKeys.has('a')||worldKeys.has('arrowleft'))dx=-1;if(worldKeys.has('d')||worldKeys.has('arrowright'))dx=1;
  if(moving&&avatar3D){const angle=Math.atan2(dx,dz);avatar3D.rotation.y=angle;avatar3D.position.x+=dx*speed;avatar3D.position.z+=dz*speed;avatar3D.position.x=THREE.MathUtils.clamp(avatar3D.position.x,-4.5,4.5);avatar3D.position.z=THREE.MathUtils.clamp(avatar3D.position.z,-16,22);}
  if(avatarMixer)avatarMixer.update(.016*(isRunning?1.35:1));
  if(avatar3D?.userData.limbs)avatar3D.userData.limbs.forEach(l=>{l.mesh.rotation.x=moving?Math.sin(worldFrame*7+l.phase)*.55:0;});
  if(avatar3D){const p=avatar3D.position;camera3D.position.lerp(new THREE.Vector3(p.x,p.y+3.25,p.z+6.5),.075);camera3D.lookAt(p.x,p.y+1.05,p.z-.15);if(isJumping)avatar3D.position.y=Math.max(0,Math.sin((worldFrame%0.55)/.55*Math.PI)*.8);else avatar3D.position.y=0;}
  renderer3D.render(scene3D,camera3D);
}
window.addEventListener('resize',()=>{const host=$('world3d');if(renderer3D&&host){camera3D.aspect=host.clientWidth/host.clientHeight;camera3D.updateProjectionMatrix();renderer3D.setSize(host.clientWidth,host.clientHeight);}});
const worldObserver=new MutationObserver(()=>{if(!$('game').classList.contains('hidden'))init3DWorld();});
worldObserver.observe($('game'),{attributes:true,attributeFilter:['class']});

// Iniciar directamente el mundo abierto al cargar la página, sin registro ni menú.
init3DWorld();
