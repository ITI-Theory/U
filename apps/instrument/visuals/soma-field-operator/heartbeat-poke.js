// heartbeat-poke.js (ISS-127, the chats' heartbeat-poke: "the heartbeat as a constant poke at the human scale"): at the
// levels where a person is (the registry's cyc_type person, proved), each heartbeat pokes the field, the same impulse,
// response and return the POKE button draws, at the somatic loop's rate (the explorer's resting bpm, the chest strap's
// when one is connected). An input, as POKE is: it never changes what a level's rows say. Each screen beats its own
// (the beats are not sent to the other screens). SETTINGS ▸ HEART (#heart=beat); off by default.

export const HEART_CHOICES = [
  { id: 'off', label: 'OFF' },
  { id: 'beat', label: 'BEAT (A POKE EACH HEARTBEAT, AT THE HUMAN SCALE)' },
];

export function createHeartbeatPoke({ bpm, here, poke }) {
  let mode = 'off';
  let next = 0;
  let timer = 0;

  function tick() {
    const now = performance.now();
    if (!here() || document.hidden) { next = 0; return; }
    const period = 60000 / Math.max(40, Math.min(160, Number(bpm()) || 68));
    if (!next) next = now + period;
    if (now < next) return;
    poke();
    next = Math.max(next + period, now + period * 0.5);
  }

  function set(value) {
    mode = HEART_CHOICES.some(choice => choice.id === value) ? value : 'off';
    clearInterval(timer);
    timer = 0;
    next = 0;
    if (mode === 'beat') timer = setInterval(tick, 40);
  }

  return { set, get mode() { return mode; } };
}
