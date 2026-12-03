// beat.js: THE BEAT (ISS-153, the nightclub; ISS-154: "the neon cave does not move to the music"). One beat for every
// view that moves to music. OFF; CLOCK, a steady kick at a tempo (140 BPM, psytrance's, by default; `?tempo=` for
// another); MICROPHONE, the room's sound (a DJ, Ableton through the speakers): the low band's energy, a kick where it
// jumps over its running mean, the tempo from the kicks' spacing; MIDI, the clock that DJ software and Live send (24
// ticks a beat: a kick on each beat, the tempo from the ticks) or a kick drum's note (channel 10, notes 35 and 36). The app's own music has no beat on purpose (H-AL's
// cautions, explorer-music.js), so the beat comes from outside it. One setting for every page: localStorage
// `soma-beat`, `?beat=` for one visit. Nothing is sent anywhere: the microphone is read in this page only.

const KEY = 'soma-beat';
export const BEAT_MODES = [['off', 'BEAT: OFF'], ['clock', 'BEAT: CLOCK'], ['mic', 'BEAT: MICROPHONE'], ['midi', 'BEAT: MIDI']];
// loaded by Node too (the checks import the explorer): the browser is touched only where there is one
const BROWSER = typeof window !== 'undefined';
const tempo = BROWSER ? Number(new URLSearchParams(location.search).get('tempo')) : 0;
let mode = 'off', bpm = tempo >= 40 && tempo <= 220 ? tempo : 140, status = 'off';
let ctx = null, analyser = null, data = null, mean = 0, kick = 0, last = 0, phase = 0, lastFlash = -1e9;
const onsets = [];

function read() {
  if (!BROWSER) return 'off';
  const q = new URLSearchParams(location.search).get('beat');
  if (BEAT_MODES.some(m => m[0] === q)) return q;
  try { return localStorage.getItem(KEY) || 'off'; } catch { return 'off'; }
}

async function startMic() {
  if (analyser || status === 'asking') return;
  status = 'asking';
  try {
    // the room as it is: no echo cancelling, no noise gate, no levelling (they flatten the kick)
    const stream = await navigator.mediaDevices.getUserMedia({ audio: { echoCancellation: false, noiseSuppression: false, autoGainControl: false } });
    ctx ??= new AudioContext();
    if (ctx.state === 'suspended') addEventListener('pointerdown', () => ctx.resume(), { once: true });
    analyser = ctx.createAnalyser();
    analyser.fftSize = 1024;
    analyser.smoothingTimeConstant = 0.2;
    ctx.createMediaStreamSource(stream).connect(analyser);
    data = new Uint8Array(analyser.frequencyBinCount);
    status = 'listening';
  } catch (e) {
    status = `no microphone (${e.name})`;
  }
}

/** One MIDI message read as the beat: { kick, bpm } or null. The clock (0xF8, 24 a beat) kicks on every 24th tick,
 *  counted from START (0xFA), and gives the tempo from the ticks' spacing; a note-on of a kick drum (channel 10,
 *  notes 35, 36) kicks. `s` keeps the count between messages. */
export function midiBeat(data, now, s) {
  const [st, note, vel] = data ?? [];
  if (st === 0xfa) { s.ticks = 0; s.lastTick = 0; return null; }
  if (st === 0xf8) {
    if (s.lastTick && now > s.lastTick) {
      const b = 60000 / (24 * (now - s.lastTick));
      if (b >= 40 && b <= 240) s.bpm = s.bpm ? s.bpm + (b - s.bpm) * 0.1 : b;
    }
    s.lastTick = now;
    const on = (s.ticks ?? 0) % 24 === 0;
    s.ticks = (s.ticks ?? 0) + 1;
    return { kick: on, bpm: s.bpm };
  }
  if ((st & 0xf0) === 0x90 && (st & 0x0f) === 9 && vel > 0 && (note === 35 || note === 36)) return { kick: true, bpm: s.bpm };
  return null;
}
const midiState = { ticks: 0, lastTick: 0, bpm: 0 };
let midiAccess = null;
async function startMidi() {
  if (midiAccess || status === 'asking') return;
  status = 'asking';
  try {
    midiAccess = await navigator.requestMIDIAccess?.();
    if (!midiAccess) { status = 'no Web MIDI (Chrome, Edge)'; return; }
    const bind = () => {
      let n = 0;
      for (const input of midiAccess.inputs.values()) {
        n++;
        input.addEventListener('midimessage', e => {
          if (mode !== 'midi') return;
          const r = midiBeat(e.data, e.timeStamp || performance.now(), midiState);
          if (r?.bpm) bpm = r.bpm;
          if (r?.kick) kick = 1;
        });
      }
      status = n ? `listening to ${n} MIDI input${n === 1 ? '' : 's'}` : 'no MIDI input';
    };
    bind();
    midiAccess.onstatechange = () => { if (mode === 'midi') bind(); };
  } catch (e) {
    status = `no MIDI (${e.name})`;
  }
}

export function setBeatMode(m) {
  mode = BEAT_MODES.some(x => x[0] === m) ? m : 'off';
  try { localStorage.setItem(KEY, mode); } catch { /* private mode */ }
  if (mode === 'mic') startMic();
  if (mode === 'midi') startMidi();
  status = mode === 'off' ? 'off' : mode === 'clock' ? 'steady' : mode === 'mic' && analyser ? 'listening' : status;
  dispatchEvent(new CustomEvent('soma-beat', { detail: mode }));
}

/** What the beat is now: its mode, its tempo and, for the microphone, whether it is heard. */
export function beatInfo() {
  return { mode, bpm: Math.round(bpm), status };
}

/** The kick now: 1 on the beat, falling towards 0 before the next; 0 when the beat is off. */
export function beatLevel(now = performance.now()) {
  const dt = last ? Math.min(0.1, Math.max(0, (now - last) / 1000)) : 0;
  last = now;
  if (mode === 'clock') {
    phase += (dt * bpm) / 60;
    kick = Math.exp(-((phase % 1) * 7));
  } else if (mode === 'mic' && analyser) {
    analyser.getByteFrequencyData(data);
    const top = Math.max(2, Math.round(150 / (ctx.sampleRate / analyser.fftSize)));   // the kick drum's band, to 150 Hz
    let s = 0;
    for (let i = 1; i <= top; i++) s += data[i];
    const low = s / top / 255;
    mean += (low - mean) * Math.min(1, dt * 2);
    kick *= Math.exp(-dt * 8);
    if (low > mean * 1.3 + 0.04 && low > 0.2 && now - (onsets.at(-1) ?? -1e9) > 250) {
      kick = 1;
      onsets.push(now);
      if (onsets.length > 17) onsets.shift();
      if (onsets.length > 4) {
        const gaps = onsets.slice(1).map((t, i) => t - onsets[i]).sort((a, b) => a - b);
        const b = 60000 / gaps[gaps.length >> 1];
        if (b >= 60 && b <= 200) bpm = b;
      }
    }
  } else if (mode === 'midi') {
    kick *= Math.exp(-dt * 8);     // set to 1 by the MIDI messages as they arrive
  } else kick = 0;
  return kick;
}

/** The strobe's flash (0 to 0.7): on the beat, or twice a second without one; at most three flashes a second (WCAG
 *  2.3.1, the photosensitivity threshold) and never full white. */
export function strobeLevel(now = performance.now()) {
  const k = beatLevel(now);
  const trigger = mode === 'off' ? (now / 500) % 1 < 0.1 : k > 0.95;
  if (trigger && now - lastFlash >= 334) lastFlash = now;
  return 0.7 * Math.exp(-(now - lastFlash) / 60);
}

/** A BEAT select bound to the setting, beside the FILTER select (SETTINGS › RICE, PAGES ▾). */
export function beatSelect(className = '') {
  const s = document.createElement('select');
  s.className = className;
  s.title = 'THE BEAT: what the views that move to music follow: a steady clock, the room\'s sound through the microphone (read here, sent nowhere), or MIDI (a clock from DJ software or Live, or a kick drum\'s note)';
  s.innerHTML = BEAT_MODES.map(([id, label]) => `<option value="${id}">${label}${id === 'clock' ? ` ${bpm}` : ''}</option>`).join('');
  s.value = mode;
  s.addEventListener('change', () => setBeatMode(s.value));
  addEventListener('soma-beat', e => { s.value = e.detail; });
  return s;
}

mode = read();
if (mode === 'mic') startMic();
else if (mode === 'midi') startMidi();
else status = mode === 'clock' ? 'steady' : 'off';
if (BROWSER) addEventListener('storage', e => { if (e.key === KEY) setBeatMode(read()); });
