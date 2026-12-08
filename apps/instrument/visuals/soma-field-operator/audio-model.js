// audio-model.js: the audio model in the app (ISS-164): public/model/audio.json (registry/audio.yaml on the USM's
// journeys, decided in Lean: AudioModel.lean, written by `lake exe audio`). The Music Studio lists the legs and makes
// their tabs; THE LEG (the EFB's flight plan) shows a leg's line. The app keeps no list of its own.
export const audio = await fetch(new URL('./model/audio.json', document.baseURI))
  .then(r => r.json())
  .catch(() => ({ legs: [], tabs: [], styles: [], voices: [], versions: 4 }));

/** A leg's audio by its two place codes (the first journey that has it), or null. */
export const legAudio = (from, to) => audio.legs.find(l => l.from === from && l.to === to) ?? null;

/** A tab's line on a leg: made (who, the gate, the versions) or what it waits for. */
export function tabLine(leg, n) {
  const t = leg.tabs.find(x => x.n === n);
  if (t) {
    const bits = [t.voice && `voice: ${t.voice}`, t.gate !== 'none' && `gate: ${t.gate}`,
      t.versions && `${t.versions} of ${audio.versions} versions${t.picked ? `, ${t.picked} picked` : ''}`];
    return bits.filter(Boolean).join(' · ') || 'started';
  }
  if (!leg.direction.length) return 'waits for a direction';
  if (n === 1) return leg.text ? 'not taken yet' : 'waits for the text';
  if (n === 2) return leg.tabs.find(x => x.n === 1)?.gate === 'pass' ? 'to make' : "waits for tab 1's gate";
  return n === 3 ? 'optional, after tab 2' : 'optional, after tab 3';
}
