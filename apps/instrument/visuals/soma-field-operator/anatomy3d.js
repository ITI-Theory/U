// anatomy3d.js: the body's real shapes (ISS-146): BodyParts3D, © The Database Center for Life Science licensed under
// CC Attribution 4.0 International; selected, merged, put in the voyage's frame and simplified by `make anatomy`
// (lib/anatomy/bp3d.py) into public/anatomy/body.glb (each mesh named, its FMA id and group in userData). Loaded on
// demand by the pages that draw a body (the body map's 3D, the voyage's outside view). Sourced as anatomy.

import * as THREE from 'three';
import { GLTFLoader } from 'three/examples/jsm/loaders/GLTFLoader.js';
import { MeshoptDecoder } from 'three/examples/jsm/libs/meshopt_decoder.module.js';

export const ANATOMY_CREDIT = 'Anatomy: BodyParts3D, © The Database Center for Life Science, CC BY 4.0';

// a look per group: the skin a faint shell, the skeleton bone, the organs their textbook colours, the brain pale
export const GROUP_LOOK = {
  body: { color: '#ffd9c7', opacity: 0.12 },
  skeleton: { color: '#efe6cf', opacity: 0.35 },
  bone: { color: '#efe6cf', opacity: 0.35 },
  organ: { color: '#d0485a', opacity: 0.6 },
  brain: { color: '#f2c9d0', opacity: 0.55 },
  vessel: { color: '#e0283a', opacity: 0.7 },
};
const ORGAN_COLOUR = { heart: '#c0283a', 'right lung': '#f08aa0', 'left lung': '#f08aa0', liver: '#8a2a2a', stomach: '#e08a6a',
  'small intestine': '#e8a07a', 'large intestine': '#c87a5a', 'right kidney': '#9a3a3a', 'left kidney': '#9a3a3a', 'urinary bladder': '#e0c070',
  'right postcentral gyrus': '#b388ff', 'left postcentral gyrus': '#b388ff', 'right precentral gyrus': '#5ee7ff', 'left precentral gyrus': '#5ee7ff',
  'right hippocampus': '#ffd166', 'left hippocampus': '#ffd166' };

let cache = null;
/** The body: { root, parts: name -> mesh }, each mesh with its own material by group (transparent, depth-sorted). */
export function loadAnatomy(url = './anatomy/body.glb') {
  cache ??= (async () => {
    const loader = new GLTFLoader();
    loader.setMeshoptDecoder(MeshoptDecoder);
    const gltf = await loader.loadAsync(url);
    const parts = {};
    gltf.scene.traverse(o => {
      if (!o.isMesh) return;
      // three's loader writes a node's spaces as underscores ("left_lung"): the parts go by their real names
      const name = o.name.replace(/_/g, ' ');
      o.geometry.computeVertexNormals();
      const group = o.userData.group ?? o.parent?.userData.group ?? 'organ';
      const look = GROUP_LOOK[group] ?? GROUP_LOOK.organ;
      o.material = new THREE.MeshStandardMaterial({ color: ORGAN_COLOUR[name] ?? look.color, transparent: true, opacity: look.opacity,
        roughness: 0.6, depthWrite: group !== 'body', side: group === 'body' ? THREE.FrontSide : THREE.DoubleSide });
      o.userData.group = group;
      o.userData.name = name;
      parts[name] = o;
    });
    return { root: gltf.scene, parts };
  })();
  return cache;
}

/** A mesh's vertices in world space (the GLB's positions are quantized under a node transform). */
export function worldVertices(mesh) {
  mesh.updateWorldMatrix(true, false);
  const p = mesh.geometry.attributes.position, out = new Float32Array(p.count * 3), v = new THREE.Vector3();
  for (let i = 0; i < p.count; i++) { v.fromBufferAttribute(p, i).applyMatrix4(mesh.matrixWorld); out[i * 3] = v.x; out[i * 3 + 1] = v.y; out[i * 3 + 2] = v.z; }
  return out;
}
