// cortex-field.js: the working model's field on the folded cortex, in WebGPU compute (ISS-180, step 4c; registered in
// commit e903fd40, the mesh amended before any result). Step 2's linear corticothalamic field (sheet_flat.py) in patch
// space on the MNI template's left mid-thickness cortex (public/anatomy/cortex.json and .bin, written by
// books/T-Theory/neuroscience/cortex_export.py with the MNI notice): RK4 at the exported step, the half delay, white
// noise per patch into the relay from a counter-based hash. The EEG is the electrode-weighted sum of phi_e every
// fs-th of a second, summed per workgroup on the GPU and finished on the CPU. Used by cortex-field.html and
// scripts/cortex-check.mjs (W9: a simulated second's wall time; B1, B2: the physics against the analytic spectrum).

const WG = 256;
const ENTRY = 256; // bytes between per-dispatch parameter blocks (minUniformBufferOffsetAlignment)

const SHADER = /* wgsl */`
struct Step { k: u32, stage: u32, sample: u32, pad: u32 };
struct Model { n: u32, R: u32, D: u32, seed: u32, dt: f32, ab: f32, apb: f32, g2: f32,
  g: f32, re2: f32, gee: f32, gei: f32, ges: f32, gse: f32, gsr: f32, gre: f32, grs: f32, gsn: f32, invsqdt: f32, pad: f32 };
@group(0) @binding(0) var<uniform> S: Step;
@group(0) @binding(1) var<uniform> M: Model;
@group(0) @binding(2) var<storage, read> base: array<f32>;
@group(0) @binding(3) var<storage, read> src: array<f32>;
@group(0) @binding(4) var<storage, read_write> dst: array<f32>;
@group(0) @binding(5) var<storage, read_write> acc: array<f32>;
@group(0) @binding(6) var<storage, read_write> histE: array<f32>;
@group(0) @binding(7) var<storage, read_write> histS: array<f32>;
@group(1) @binding(0) var<storage, read> rowPtr: array<u32>;
@group(1) @binding(1) var<storage, read> colIdx: array<u32>;
@group(1) @binding(2) var<storage, read> wts: array<f32>;
@group(1) @binding(3) var<storage, read> diag: array<f32>;

fn pcg(v: u32) -> u32 {
  let s = v * 747796405u + 2891336453u;
  let w = ((s >> ((s >> 28u) + 4u)) ^ s) * 277803737u;
  return (w >> 22u) ^ w;
}
fn gauss(i: u32, k: u32) -> f32 {
  let h1 = pcg(i ^ pcg(k ^ pcg(M.seed)));
  let h2 = pcg(h1 ^ 0x9e3779b9u);
  let u1 = (f32(h1 >> 8u) + 1.0) / 16777217.0;
  let u2 = f32(h2 >> 8u) / 16777216.0;
  return sqrt(-2.0 * log(u1)) * cos(6.283185307 * u2);
}

@compute @workgroup_size(${WG})
fn stage(@builtin(global_invocation_id) gid: vec3<u32>) {
  let i = gid.x;
  let n = M.n;
  if (i >= n) { return; }
  let pe = src[i]; let pe1 = src[n + i]; let u = src[2u * n + i]; let u1 = src[3u * n + i];
  let s = src[4u * n + i]; let s1 = src[5u * n + i]; let r = src[6u * n + i]; let r1 = src[7u * n + i];
  var lap = diag[i] * pe;
  for (var j = rowPtr[i]; j < rowPtr[i + 1u]; j = j + 1u) { lap = lap + wts[j] * src[colIdx[j]]; }
  let kr = S.k % M.R;
  let i0 = ((kr + M.R - M.D) % M.R) * n + i;
  let i1 = ((kr + M.R - M.D + 1u) % M.R) * n + i;
  var de = histE[i0]; var ds = histS[i0];
  if (S.stage == 3u) { de = histE[i1]; ds = histS[i1]; }
  else if (S.stage != 0u) { de = 0.5 * (histE[i0] + histE[i1]); ds = 0.5 * (histS[i0] + histS[i1]); }
  let noise = gauss(i, S.k) * M.invsqdt;
  var f: array<f32, 8>;
  f[0] = pe1;
  f[1] = M.g2 * (u - pe + M.re2 * lap) - 2.0 * M.g * pe1;
  f[2] = u1;
  f[3] = M.ab * (M.gee * pe + M.gei * u + M.ges * ds - u) - M.apb * u1;
  f[4] = s1;
  f[5] = M.ab * (M.gse * de + M.gsr * r + M.gsn * noise - s) - M.apb * s1;
  f[6] = r1;
  f[7] = M.ab * (M.gre * de + M.grs * s - r) - M.apb * r1;
  for (var v = 0u; v < 8u; v = v + 1u) {
    let at = v * n + i;
    if (S.stage == 0u) { acc[at] = f[v]; dst[at] = base[at] + 0.5 * M.dt * f[v]; }
    else if (S.stage == 1u) { acc[at] = acc[at] + 2.0 * f[v]; dst[at] = base[at] + 0.5 * M.dt * f[v]; }
    else if (S.stage == 2u) { acc[at] = acc[at] + 2.0 * f[v]; dst[at] = base[at] + M.dt * f[v]; }
    else { dst[at] = base[at] + M.dt / 6.0 * (acc[at] + f[v]); }
  }
  if (S.stage == 3u) {
    let w = ((kr + 1u) % M.R) * n + i;
    histE[w] = dst[i];
    histS[w] = dst[4u * n + i];
  }
}
`;

const REDUCE = /* wgsl */`
struct Step { k: u32, stage: u32, sample: u32, pad: u32 };
@group(0) @binding(0) var<uniform> S: Step;
@group(0) @binding(1) var<storage, read> y: array<f32>;
@group(0) @binding(2) var<storage, read> elec: array<f32>;
@group(0) @binding(3) var<storage, read_write> partials: array<f32>;
var<workgroup> buf: array<f32, ${WG}>;
@compute @workgroup_size(${WG})
fn reduce(@builtin(global_invocation_id) gid: vec3<u32>, @builtin(local_invocation_id) lid: vec3<u32>,
          @builtin(workgroup_id) wid: vec3<u32>, @builtin(num_workgroups) nwg: vec3<u32>) {
  let n = arrayLength(&elec);
  var v = 0.0;
  if (gid.x < n) { v = elec[gid.x] * y[gid.x]; }
  buf[lid.x] = v;
  workgroupBarrier();
  for (var s = ${WG / 2}u; s > 0u; s = s >> 1u) {
    if (lid.x < s) { buf[lid.x] = buf[lid.x] + buf[lid.x + s]; }
    workgroupBarrier();
  }
  if (lid.x == 0u) { partials[S.sample * nwg.x + wid.x] = buf[0]; }
}
`;

export async function loadCortex(base = '') {
  const meta = await (await fetch(`${base}anatomy/cortex.json`)).json();
  const bin = await (await fetch(`${base}anatomy/cortex.bin`)).arrayBuffer();
  const arr = {};
  for (const [k, l] of Object.entries(meta.layout)) {
    arr[k] = l.type === 'f32' ? new Float32Array(bin, l.offset, l.length) : new Uint32Array(bin, l.offset, l.length);
  }
  return { meta, arr };
}

export async function createField(cortex, { seed = 1 } = {}) {
  const adapter = await navigator.gpu?.requestAdapter({ powerPreference: 'high-performance' });
  if (!adapter) throw new Error('no WebGPU adapter');
  const { meta, arr } = cortex;
  const n = meta.vertices, R = meta.delaySteps + 2;
  const need = R * n * 4;
  if (need > adapter.limits.maxStorageBufferBindingSize) throw new Error(`the delay buffer (${need} bytes) exceeds the adapter's limit`);
  // the stage kernel binds 10 storage buffers (WebGPU's default per-stage limit is 8)
  if (adapter.limits.maxStorageBuffersPerShaderStage < 10) throw new Error('the adapter allows fewer than 10 storage buffers a stage');
  const device = await adapter.requestDevice({ requiredLimits: { maxStorageBufferBindingSize: need, maxBufferSize: need, maxStorageBuffersPerShaderStage: 10 } });
  device.addEventListener('uncapturederror', e => console.error(`WebGPU: ${e.error.message}`));
  const every = Math.round(1 / (meta.fs * meta.dt));
  const ST = GPUBufferUsage.STORAGE, CD = GPUBufferUsage.COPY_DST, CS = GPUBufferUsage.COPY_SRC;
  const mk = (size, usage) => device.createBuffer({ size: Math.max(16, Math.ceil(size / 4) * 4), usage });
  const upload = a => { const b = mk(a.byteLength, ST | CD); device.queue.writeBuffer(b, 0, a); return b; };
  const Y = [mk(8 * n * 4, ST | CD), mk(8 * n * 4, ST | CD)], T = [mk(8 * n * 4, ST), mk(8 * n * 4, ST)];
  const acc = mk(8 * n * 4, ST), histE = mk(need, ST | CD), histS = mk(need, ST | CD);
  const rowPtr = upload(arr.rowPtr), colIdx = upload(arr.colIdx), wts = upload(arr.weights), diag = upload(arr.diag);
  const elec = upload(arr.electrode);
  const g = meta.gains, a = meta.alpha, b = meta.beta;
  const model = new ArrayBuffer(80);
  new Uint32Array(model, 0, 4).set([n, R, meta.delaySteps, seed]);
  new Float32Array(model, 16, 16).set([meta.dt, a * b, a + b, meta.gamma ** 2, meta.gamma, meta.re ** 2, g.ee, g.ei, g.es,
    g.se, g.sr, g.re, g.rs, g.sn, 1 / Math.sqrt(meta.dt), 0]);
  const modelBuf = mk(80, GPUBufferUsage.UNIFORM | CD);
  device.queue.writeBuffer(modelBuf, 0, model);
  const CHUNK = every; // one EEG sample per chunk
  const stepBuf = mk(ENTRY * (4 * CHUNK + 1), GPUBufferUsage.UNIFORM | CD);
  const nwg = Math.ceil(n / WG);

  const mod = device.createShaderModule({ code: SHADER });
  const red = device.createShaderModule({ code: REDUCE });
  const info = [await mod.getCompilationInfo(), await red.getCompilationInfo()].flatMap(i => i.messages).filter(m => m.type === 'error');
  if (info.length) throw new Error(info.map(m => `${m.lineNum}: ${m.message}`).join('\n'));
  const L0 = device.createBindGroupLayout({ entries: [
    { binding: 0, visibility: GPUShaderStage.COMPUTE, buffer: { type: 'uniform', hasDynamicOffset: true } },
    { binding: 1, visibility: GPUShaderStage.COMPUTE, buffer: { type: 'uniform' } },
    { binding: 2, visibility: GPUShaderStage.COMPUTE, buffer: { type: 'read-only-storage' } },
    { binding: 3, visibility: GPUShaderStage.COMPUTE, buffer: { type: 'read-only-storage' } },
    ...[4, 5, 6, 7].map(binding => ({ binding, visibility: GPUShaderStage.COMPUTE, buffer: { type: 'storage' } })),
  ] });
  const L1 = device.createBindGroupLayout({ entries: [0, 1, 2, 3].map(binding => ({ binding, visibility: GPUShaderStage.COMPUTE, buffer: { type: 'read-only-storage' } })) });
  const pipe = device.createComputePipeline({ layout: device.createPipelineLayout({ bindGroupLayouts: [L0, L1] }), compute: { module: mod, entryPoint: 'stage' } });
  const LR = device.createBindGroupLayout({ entries: [
    { binding: 0, visibility: GPUShaderStage.COMPUTE, buffer: { type: 'uniform', hasDynamicOffset: true } },
    { binding: 1, visibility: GPUShaderStage.COMPUTE, buffer: { type: 'read-only-storage' } },
    { binding: 2, visibility: GPUShaderStage.COMPUTE, buffer: { type: 'read-only-storage' } },
    { binding: 3, visibility: GPUShaderStage.COMPUTE, buffer: { type: 'storage' } },
  ] });
  const rpipe = device.createComputePipeline({ layout: device.createPipelineLayout({ bindGroupLayouts: [LR] }), compute: { module: red, entryPoint: 'reduce' } });
  const csr = device.createBindGroup({ layout: L1, entries: [rowPtr, colIdx, wts, diag].map((buffer, binding) => ({ binding, resource: { buffer } })) });
  const stepRes = { buffer: stepBuf, size: 16 };
  // the four stages for a step whose state is in Y[p]: Y[p] -> T0 -> T1 -> T0 -> Y[1 - p]
  const groups = [0, 1].map(p => [[Y[p], T[0]], [T[0], T[1]], [T[1], T[0]], [T[0], Y[1 - p]]].map(([src, dst]) =>
    device.createBindGroup({ layout: L0, entries: [
      { binding: 0, resource: stepRes }, { binding: 1, resource: { buffer: modelBuf } }, { binding: 2, resource: { buffer: Y[p] } },
      { binding: 3, resource: { buffer: src } }, { binding: 4, resource: { buffer: dst } }, { binding: 5, resource: { buffer: acc } },
      { binding: 6, resource: { buffer: histE } }, { binding: 7, resource: { buffer: histS } }] })));

  let k = 0, sample = 0, partials = null, rgroups = null, capacity = 0;
  const stepData = new Uint32Array(ENTRY / 4 * (4 * CHUNK + 1));

  function reset(samples) {
    k = 0; sample = 0;
    for (const buf of [...Y, histE, histS]) device.queue.writeBuffer(buf, 0, new Float32Array(buf.size / 4));
    if (samples > capacity) {
      partials?.destroy();
      capacity = samples;
      partials = mk(samples * nwg * 4, ST | CS);
      rgroups = [0, 1].map(p => device.createBindGroup({ layout: LR, entries: [
        { binding: 0, resource: stepRes }, { binding: 1, resource: { buffer: Y[p] } }, { binding: 2, resource: { buffer: elec } },
        { binding: 3, resource: { buffer: partials } }] }));
    }
  }

  // one chunk: `every` steps, the EEG sampled after its first step (sheet_flat.py: at k % every == 0)
  function chunk(record) {
    for (let s = 0; s < CHUNK; s++) for (let st = 0; st < 4; st++) stepData.set([k + s, st, 0, 0], (ENTRY / 4) * (4 * s + st));
    stepData.set([0, 0, record ? sample : 0, 0], (ENTRY / 4) * 4 * CHUNK);
    device.queue.writeBuffer(stepBuf, 0, stepData);
    const enc = device.createCommandEncoder();
    const pass = enc.beginComputePass();
    for (let s = 0; s < CHUNK; s++) {
      const p = (k + s) % 2;
      pass.setPipeline(pipe);
      pass.setBindGroup(1, csr);
      for (let st = 0; st < 4; st++) {
        pass.setBindGroup(0, groups[p][st], [ENTRY * (4 * s + st)]);
        pass.dispatchWorkgroups(nwg);
      }
      if (s === 0 && record) {
        pass.setPipeline(rpipe);
        pass.setBindGroup(0, rgroups[1 - p], [ENTRY * 4 * CHUNK]);
        pass.dispatchWorkgroups(nwg);
      }
    }
    pass.end();
    device.queue.submit([enc.finish()]);
    k += CHUNK;
    if (record) sample++;
  }

  // run `seconds` of simulated time; record the EEG if asked; return the wall time (ms)
  async function run(seconds, { record = false } = {}) {
    const chunks = Math.round(seconds * meta.fs);
    const t0 = performance.now();
    for (let c = 0; c < chunks; c++) {
      chunk(record);
      if (c % 50 === 49) await device.queue.onSubmittedWorkDone();
    }
    await device.queue.onSubmittedWorkDone();
    return performance.now() - t0;
  }

  async function eeg() {
    const read = device.createBuffer({ size: sample * nwg * 4, usage: GPUBufferUsage.MAP_READ | CD });
    const enc = device.createCommandEncoder();
    enc.copyBufferToBuffer(partials, 0, read, 0, sample * nwg * 4);
    device.queue.submit([enc.finish()]);
    await read.mapAsync(GPUMapMode.READ);
    const p = new Float32Array(read.getMappedRange());
    const out = new Float64Array(sample);
    for (let s = 0; s < sample; s++) { let v = 0; for (let w = 0; w < nwg; w++) v += p[s * nwg + w]; out[s] = v; }
    read.unmap(); read.destroy();
    return out;
  }

  const ai = adapter.info ?? {};
  return { n, dt: meta.dt, every, reset, run, eeg, adapter: { vendor: ai.vendor, architecture: ai.architecture }, device };
}
