import { createClient } from 'https://esm.sh/@supabase/supabase-js@2.57.4';
import { mountWorld3D } from './world3d.js';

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
  requestAnimationFrame(() => mountWorld3D($('world3d')));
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
    renderGame(); showScreen('game'); requestAnimationFrame(() => mountWorld3D($('world3d'))); toast('¡Tu vida en Cuba acaba de comenzar!');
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
