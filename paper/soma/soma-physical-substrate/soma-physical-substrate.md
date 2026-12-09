---
title: "The Physical Substrate of the Soma-Field"
subtitle: "Biotensegrity, Fascial Interoception, and Bioelectric Correlates of Emotional Field Dynamics"
author: "Alistair Johnson"
orcid: "0009-0007-2194-0850"
institute: "Independent Researcher, Zurich, Switzerland"
date: "May 2026"
lang: en-GB
abstract: |
  The Soma-Field model describes emotional dynamics as a tensor-valued field over an
  attractor landscape, formally equivalent to a Hopfield network with topological
  structure [@johnson2026b]. The model remains a theoretical and computational
  framework: QUANT-EXP-1 is an exact 8-qubit statevector simulation that tests
  model-class reachability, not a hardware, therapeutic, or biological validation
  [@johnson2026c]. What it does not address is the possible physical substrate in
  which such a field could be instantiated in living tissue.

  This paper identifies three bodies of empirical research that may constrain such
  a substrate. Biotensegrity [@ingber1997; @ingber2003; @levin2002] motivates the
  body as a pre-tensioned continuous mechanical network at multiple scales: a
  candidate architecture through which somatic perturbations could propagate beyond
  local lever chains. Fascial-interstitial continuity research [@langevin2009;
  @schleip2003; @oschman2016] identifies fascia as an active innervated signalling
  tissue and a contributor to interoception; it motivates, but does not yet establish,
  a quantitative mapping between fascial stiffness and Hopfield attractor depth.
  Biofield physiology [@popp2003; @ho1998; @mccratychildre2010; @rubik2015] reports
  electromagnetic and biophotonic observables from living tissue in a contested
  literature; these are treated here as candidate field correlates, not as an
  established identification.

  Three explicit bridges are proposed. Fascial armoring is modelled as high energy
  barriers in the attractor landscape; myofascial release is hypothesised as barrier
  lowering rather than barrier crossing; therapist-client physiological entrainment
  is proposed as a possible physical analogue of attunement (one person's soma-field
  modified by contact with another's). Each bridge generates testable predictions outside the
  computational domain.
keywords:
  - soma-field
  - biotensegrity
  - fascia
  - fascial interoception
  - biofield
  - Hopfield network
  - physical substrate
  - mechanotransduction
  - somatic psychology
  - trauma
bibliography: bibliography.bib
ai-use: |
  During the preparation of this work the author used GitHub Copilot (in Visual Studio Code) in order to edit
  and check the text, format the citations and check each reference against Crossref and draw the figures from
  the paper's own equations, and Google Search's AI Mode and NotebookLM in order to discuss and test the ideas
  while developing them. After using these tools, the author reviewed and edited the content as needed and takes
  full responsibility for the content of the published article.
ai-use-status: draft   # ISS-137: Copilot's draft from Sherlock's evidence (make -C sherlock ai-use); the author approves
---

---

# The Missing Layer

The Soma-Field model [@johnson2026b] proposes to describe limbic/somatic coupling using a field-theoretic formal apparatus: tensor-valued dynamics, Hopfield energy functionals, and topological barriers between attractor states. This remains a modelling assumption rather than a completed physical identification.

That mathematical work defines the model's formal and computational scaffold. What
it leaves open is a question that sits one level below the mathematics: *what is the
body made of, such that it could host a field like this?*

The Hopfield attractor landscape is an abstract object. For it to describe a physical
organism, there must be a physical substrate — tissue, architecture, medium — that
implements the attractor dynamics, propagates the somatic wave, and generates the
coherent state that the mathematics describes. The model says there is a somatic wave
$\mathbf{E}_\text{body}(x, t)$. The question is: what physical thing is that wave
a description of?

Three independent bodies of experimental and theoretical research converge on this
substrate. They were developed largely in parallel, each with its own language, none
formulated with the soma-field model in mind. This paper argues they are describing
the same system at three different scales of resolution:

1. **Architecture** (§2): Biotensegrity theory establishes the mechanical network
   structure through which somatic signals could propagate beyond local joints. This
   is a candidate physical basis for the spatial extent of
   $\mathbf{E}_\text{body}(x, t)$.

2. **Substrate** (§3): Fascial-interstitial continuity research identifies the specific
   tissue — fascia — that may contribute to a body-wide signalling medium, and documents
   the interoceptive pathway from peripheral tissue to cortical representation. The
   proposed correspondence between fascial stiffness and attractor depth is
   developed as a testable hypothesis here.

3. **Field correlate** (§4): Biofield physiology documents coherent electromagnetic
   and biophotonic emissions from living tissue that are the most plausible physical
   candidates for the field itself — not the network that hosts it, but the coherent
   state that the network generates.

Section §5 states the three explicit bridges to the formal model. Section §6 lists
the testable predictions that follow.

---

# Biotensegrity: The Architecture of the Somatic Wave

## The Lever Model is Wrong

Standard physiological and biomechanical models treat the body as a rigid-lever
system: bones as struts, muscles as cables pulling across pin-joint connections,
forces transmitted locally from joint to joint. This model works tolerably well for
gross locomotion analysis but fails to account for whole-body responses to local
perturbation, and fails completely at the cellular scale.

Ingber's tensegrity model [@ingber1997; @ingber2003] replaces this with a different
architecture. In a tensegrity structure, rigid compression elements (in the body:
bone, cartilage) float within a continuous network of tension elements (fascia,
tendon, ligament, muscle), and mechanical prestress is distributed throughout the
network simultaneously. There are no isolated pin-joints: the whole system is
pre-loaded, so perturbation anywhere propagates everywhere.

Levin extended this framework to the full organism [@levin2002], arguing that
biotensegrity is not merely a useful approximation but the correct architectural
description at every scale: from the cytoskeleton of individual cells through the
deep fascial planes to gross musculoskeletal anatomy. Each scale implements the same
tensegrity geometry. Each is mechanically continuous with the others. The
architecture is fractal.

## Global Propagation

The modelling consequence of this architecture is that mechanical information need
not be restricted to joint-to-joint lever chains. It can propagate through
the prestressed fascial network to the whole organism simultaneously, with the
spatial distribution governed by the topology and stiffness of the network rather
than anatomical lever arms.

This is supported by experimental work on connective tissue displacement.
Langevin's group showed that needle manipulation can produce tissue displacement
patterns along connective-tissue planes beyond the insertion point [@langevin2009].
For the present model, this supports treating the body as a continuous tensioned
whole as well as a collection of local structures.

The speed of this propagation is also relevant. Axonal conduction operates over
millisecond timescales, while mechanical and electromagnetic perturbations in
prestressed media may propagate on faster local timescales depending on tissue and
measurement conditions. The model therefore treats the biotensegrity medium as a
candidate contributor to rapid whole-body somatic coordination, not as a replacement
for neural signalling.

## Correspondence to the Somatic Wave

The Soma-Field model posits a somatic wave $\mathbf{E}_\text{body}(x, t)$ — a
field defined over the body, propagating continuously, carrying emotional-somatic
information. The question "how can a perturbation in one body region give rise to
a global somatic state?" has typically been answered by appeal to the nervous
system: proprioception, interoception, vagal signalling. These are real and
important, but they are axonal (slow, discrete) and do not account for the observed
speed and spatial coherence of whole-body somatic responses.

Biotensegrity provides a plausible continuous mechanical medium for the model. The
proposed correspondence is:

> The body's biotensegrity network is a **candidate physical implementation** of
> $\mathbf{E}_\text{body}(x, t)$. The tensor field over the body in the
> mathematical model is hypothesised to correspond to the mechanical stress tensor
> distributed across the fascial network in the physical organism.

Both are spatially extended. Both propagate continuously. Both couple to the neural
wave at every point: every mechanoreceptor in the fascia is a coupling node between
$\mathbf{E}_\text{body}$ and $\mathbf{E}_\text{neural}$.

On this reading, the somatic wave is not merely an analogy to a continuous-medium
wave; it is modelled as such a wave in the fascial network. The co-identification
[@johnson2026a] is architectural under this substrate hypothesis.

---

# Fascial-Interstitial Continuity: The Pathway and the Armoring

## Fascia as Active Signalling Tissue

The classical anatomical view of fascia — as inert white packaging, the sheaths
that dissectors clear away to reach the "real" anatomy — was overturned by
experimental work beginning in the 1990s.

Schleip's review [@schleip2003] documented that fascia contains all four classes of
mechanosensory nerve endings: Ruffini corpuscles (respond to lateral stretch),
Golgi tendon organs (respond to compression), Pacinian corpuscles (vibration and
rapid changes), and type IV free nerve endings (polymodal: mechanical deformation,
temperature, chemical changes). The type IV endings are especially significant:
they project primarily to the insular cortex via lamina I of the spinal cord —
the Craig interoceptive pathway [@craig2003] — and constitute the neurological
candidate substrate of body-felt emotional experience, not merely visceral sensation.

Langevin's work established that fascia actively participates in signalling:
mechanical deformation produces fibroblast shape changes, cytoskeletal
reorganisation, and gene expression changes on timescales from seconds to minutes
[@langevin2009]. The tissue is a transducer, not a cable.

Oschman's "living matrix" model [@oschman2016] extends this further: the entire
connective tissue system — fascia, interstitium, extracellular matrix — constitutes
a continuous liquid-crystalline semiconductor network. Piezoelectric effects in
collagen generate electrical potentials under mechanical stress. DC currents flow
through the network continuously. The fascial system is simultaneously mechanical,
chemical, and electrical.

## The Interoceptive Pathway

Interoception — the body's sensing of its own internal state — is treated as the
somatic input channel of the Soma-Field model. In the model, it contributes to
updates of the body schema and to the effective energy functional of the attractor
landscape.

The fascial pathway of interoception is now well characterised [@schleip2003;
@craig2003; @garfinkel2016]: type IV free nerve endings in deep fascia, visceral
fascia, and interstitial tissue → lamina I neurons of the dorsal horn → thalamus →
anterior insular cortex. This is the Craig pathway, increasingly recognised as the
neurological substrate of emotional experience proper, distinct from and
complementary to the classical somatosensory pathway.

A cautious clinical hypothesis follows: interoceptive differences reported in ASC,
CPTSD, and related conditions [@garfinkel2016] may involve both tissue-level
signalling and central processing. The present model does not diagnose the cause of
any individual's symptoms and does not prescribe treatment; it motivates empirical
work on whether fascia-focused and somatic interventions measurably alter
interoceptive signals.

## Fascial Armoring as Attractor Depth

This section develops the most important connection in this paper.

Wilhelm Reich introduced "character armoring" — the clinical observation that chronic
emotional states (fear, shame, traumatic holding) produce corresponding patterns of
chronic muscular and somatic tension. The observation was clinically compelling but
had no formal model. It was a phenomenology without a mechanism.

Schleip and subsequent fascia researchers motivate a tissue-level component:
chronic muscular holding can be accompanied by changes in fascial tone and stiffness,
which are in principle quantifiable by ultrasound elastography [@schleip2003]. This
paper treats the proposed mapping from trauma history to region-specific fascial
stiffness as a research hypothesis. Regions such as the psoas, diaphragm, posterior
cervical chain, thoracic fascia, and pelvic floor are candidate sites for measurement,
not diagnostic signatures.

In the Hopfield model, the attractor landscape is characterised by energy barriers
$W_{ij}$ between attractor states. The Fear basin has a high energy barrier. The
computational experiment QUANT-EXP-1 [@johnson2026c] is an exact 8-qubit statevector
simulation showing model-class reachability in the barrier cases tested; it does not
establish biological barrier crossing or therapeutic efficacy.

The bridge:

$$\text{fascial stiffness at region } r \;\leftrightarrow\; |W_{ij}| \text{ for state transition involving } r$$

{{Visualize | fascial-armoring-as-attractor-depth | process-diagram:soma | steps="stiffness at r, barrier |W_ij|, transition data"; layout=line; expect_steps=3 }} The correspondence in the displayed bridge as a three-step empirical programme: measure a regional stiffness, map it to an effective barrier parameter, then compare it with transition data. The diagram labels an open hypothesis, not an established clinical mechanism.

High fascial stiffness is therefore hypothesised to track a high effective energy
barrier. On this model, the organism may be constrained by tissue-level as well as
neural dynamics. This offers a formal reading of van der Kolk's title [@vdkolk2014]:
the body may carry measurable correlates of trauma history, while the precise mapping
to attractor depth remains to be established.

The quantitative hypothesis is that barrier magnitudes of the kind used in
QUANT-EXP-1 may have physical correlates in fascial stiffness values measurable in
kPa (shear-wave elastography units). The mapping is not known yet; establishing
whether such a correspondence exists is part of the empirical programme in §6.

## Myofascial Release as Barrier Lowering

QUANT-EXP-1 simulates a quantum-adjacent pathway that reaches barriers that the
cold classical baseline did not reach in the tested model. This was framed
computationally. The fascial literature
provides a physical translation that clarifies an important distinction.

**Classical barrier crossing** (hot classical or quantum):
The system transitions from one attractor to another while the barrier remains intact.
This corresponds, within the model, either to high-arousal state transitions
(classical thermal dynamics) or to the quantum-adjacent mechanism simulated in
QUANT-EXP-1.

**Myofascial release** (barrier reduction):
Manual intervention is hypothesised to reduce fascial stiffness, a quantity that
can be measured pre/post by elastography. In the model, such reduction would not
push the system over the barrier; it would *lower* the barrier so that transitions
become more accessible by classical means.

This distinction — barrier lowering versus barrier crossing — may explain the
phenomenology of different therapeutic modalities and why they are experienced
differently:

- Somatic bodywork (Rolfing, myofascial release, craniosacral) *reshapes the landscape*.
  The client often reports gradual deepening ease, reduction of chronic holding, and
  access to emotional material that was previously unavailable without drama.
- High-intensity interventions (EMDR reprocessing, breathwork, certain trauma
  protocols) may be *crossing a barrier that remains intact*: sudden, non-linear
  transitions, sometimes dramatic releases, the characteristic "before and after"
  quality of a topological transition.

Both produce movement in the attractor landscape. The mechanism is different. The
soma-field model, grounded in the fascial correspondence, now predicts this
difference and makes it testable (§6).

---

# Biofield Physiology: The Field Correlate

## Living Systems Emit Coherent Fields

The soma-field is a mathematical field — an abstract object defined by its equations.
For it to be physically real rather than merely useful, it must have a physical
correlate: some measurable property of the organism that corresponds to the field's
state. Three lines of evidence point toward coherent electromagnetic and biophotonic
emissions as candidates.

**Biophoton emission** [@popp2003]:
All living cells emit ultra-weak light in the visible to near-UV range. This is not
blackbody radiation (which would require far higher temperatures) but coherent
emission with photon statistics more consistent with laser emission than thermal
sources. Popp argues that this biophotonic field constitutes a real-time
communication channel, carrying coherent information across tissue faster than any
biochemical signal. The field is state-sensitive: stress, illness, and emotional
perturbation all produce measurable changes in biophotonic emission patterns.

**Liquid crystalline living matrix** [@ho1998]:
Ho's model proposes that the connective tissue system — specifically the liquid
crystalline ordering of collagen, water, and proteoglycans — constitutes a quantum
coherent medium. Proton conduction and electronic charge delocalisation through this
medium produce a macroscopic coherent quantum state distributed across the organism.
This is not the Penrose-Hameroff proposal (which is neuron-centred and operates via
microtubules); Ho's coherent organism is body-centred and connective tissue-centred,
and is a candidate medium in which the Soma-Field could be represented physically.

**Heart-brain coherence** [@mccratychildre2010]:
The heart generates a toroidal electromagnetic field measurable at distances from
the body, with spectral content reflecting the organism's emotional state.
Heart rate variability (HRV) in the low-frequency band (approximately 0.1 Hz)
indexes the balance between sympathetic and parasympathetic regulation — the
physiological correlate of transitions between Fear-dominant and Awe-dominant states
in the soma-field model. McCraty's group reports that physiological rhythms entrain
between proximate individuals: measurable cardiac coherence synchronisation occurs
between therapist and client, between individuals in rapport, and between individuals
and coherent social environments. This entrainment claim is based on simultaneous
physiological recording, though its interpretation remains debated.

## The Rubik Synthesis

Rubik, Muehsam, Hammerschlag, and Jain [@rubik2015] published a systematic review
of the biofield hypothesis in 2015, collating evidence from biophoton research,
bioelectromagnetics, traditional medicine, and clinical trials. Their conclusion is
deliberately conservative: the biofield hypothesis — that living organisms generate
and respond to coherent electromagnetic and biophotonic fields beyond what is
explained by classical biochemistry — is supported by a substantial and growing body
of evidence, but mechanism and theoretical framework remain contested.

From the Soma-Field perspective, the contested terrain becomes a set of testable
coupling hypotheses: the theoretical framework is a field on a Hopfield attractor
landscape, and biofield observables are possible physical manifestations of that
field. The soma-field model does not prove the biofield; it provides one theoretical
frame within which biofield evidence can be interpreted.

What the soma-field predicts is that the biofield — whatever its physical implementation
— will show attractor-like behaviour: it will tend to occupy characteristic states,
resist perturbation away from those states, and show non-classical transitions
between states when the barrier is sufficiently large. HRV coherence, biophotonic
emission, and DC skin conductance are all candidate observables. Which observable
best couples to which component of the tensor field is an empirical question that
this model now makes precise enough to ask.

## Scope and Epistemic Status

The biofield section of this argument carries more epistemic weight than §§2–3, and
this should be stated explicitly. Biotensegrity and fascial signalling are
well-supported by peer-reviewed experimental evidence in mainstream biomechanics,
cell biology, and clinical science. The biofield claims are supported by evidence in
a more contested terrain, and the proposed identification between the soma-field's
formal structure and the organism's EM/biophotonic emissions is a hypothesis, not
an established result.

What this paper claims in §4 is modest: these are the best current physical candidates
for the field correlate; they are consistent with the formal model; they generate
testable predictions (§6). The stronger claim — that the soma-field *is* the biofield,
formally — requires empirical work that does not yet exist.

---

# Three Bridges to the Formal Model

This section states the three principal connections between the physical substrate
literature and the formal soma-field model, in a form that makes their testability
explicit.

## Bridge 1: Fascial Armoring = Attractor Depth

**Physical hypothesis** [@schleip2003]: Chronic stress or trauma-related holding
may be associated with elevated fascial stiffness, measurable by ultrasound
shear-wave elastography, with spatial patterns that require empirical mapping.

**Formal correspondence**: Fascial stiffness at region $r$ maps to $|W_{ij}|$, the
energy barrier between attractor states $i$ and $j$ in the Hopfield network, where
$r$ is the somatic representation zone of the relevant emotional state pair.
High stiffness = high barrier = deep attractor basin.

**Testable prediction 1**: Populations with documented high-barrier emotional
states (CPTSD, complex trauma, chronic anxiety disorder) should show systematically
elevated fascial stiffness in regions corresponding to the somatic representation
of those states (diaphragm, psoas, posterior cervical chain), compared with matched
controls. This is measurable by ultrasound elastography independently of any
subjective report, and the effect should be graded by trauma severity.

## Bridge 2: Myofascial Release = Barrier Lowering

**Physical claim** [@schleip2003]: Manual and movement-based interventions that
target the fascial network produce measurable reductions in fascial stiffness and
corresponding changes in interoceptive sensitivity and emotional availability.

**Formal correspondence**: These interventions reduce $|W_{ij}|$. They do not
necessarily produce a state transition; they reshape the energy landscape to make
transitions more accessible. If initial barrier is $W = -12$ and intervention reduces
it to $W = -6$, QUANT-EXP-1 motivates the hypothesis that classical thermal
dynamics may cross a barrier previously accessible only through the simulated
quantum-adjacent pathway.

**Testable prediction 2**: The probability of emotional state transition following
myofascial release should increase monotonically with the degree of reduction in
fascial stiffness. This is testable by measuring both pre/post fascial stiffness
(elastography) and pre/post emotional state (validated affect measures + HRV) in a
within-subjects design across a series of somatic therapy sessions.

**Testable prediction 3**: The phenomenological *character* of the transition
should differ predictably: sessions that lower the barrier significantly should
produce gradual, integrative shifts; sessions that trigger a crossing of a high
barrier (large, rapid state transition) should produce different qualitative reports.
The model predicts this without any additional assumptions.

## Bridge 3: Therapist-Client Entrainment = Attunement

**Physical hypothesis** [@mccratychildre2010]: In some therapeutic or rapport-rich
contacts, measurable physiological entrainment may occur between participants —
including cardiac coherence synchronisation and mutual modulation of HRV spectra.
The strength, specificity, and outcome relevance of this entrainment remain empirical
questions.

**Formal correspondence**: This is proposed as a physical analogue of
**attunement** — the process by which the observer's
soma-field is modelled as modified by contact with another's soma-field. The
mathematical treatment describes tensor product coupling; the candidate physical
implementation is fascial and electromagnetic entrainment. Therapeutic resonance is
therefore a hypothesis about coupled attractor landscapes, not an established
mechanism of clinical outcome.

**Testable prediction 4**: The degree of measurable physiological entrainment
(HRV coherence synchronisation) between therapist and client should predict
therapeutic outcome — reduction in client fascial stiffness and shift in validated
affect measures — independently of the specific technique used. Sessions with high
physiological coherence should outperform sessions with low coherence, across
modality.

---

# Testable Predictions

The bridges in §5 generate six primary empirical predictions, ordered from most to
least accessible with current instrumentation:

| # | Prediction | Method | Population |
|---|---|---|---|
| Prediction 1 | CPTSD/complex-trauma populations show elevated fascial stiffness in diaphragm, psoas, posterior cervical chain vs matched controls | Shear-wave ultrasound elastography | CPTSD vs. controls (n $\geq$ 40 per group) |
| Prediction 2 | Somatic intervention is associated with reduced fascial stiffness; degree of reduction predicts probability of self-reported emotional state shift | Elastography pre/post + validated affect measures | Somatic therapy clients (within-subjects) |
| Prediction 3 | Barrier-lowering sessions (gradual stiffness reduction) produce qualitatively different transition phenomenology from barrier-crossing sessions (acute large shifts) | Mixed methods: elastography + structured interview | Rolfing or myofascial release series |
| Prediction 4 | Therapist-client HRV coherence predicts session outcome independently of technique | Simultaneous ECG coherence + validated outcomes | Therapist-client dyads, multiple modalities |
| Prediction 5 | Biophotonic emission from CPTSD populations differs from controls at characteristic emission bands (500–800 nm) | Ultra-weak photon measurement (photomultiplier) | CPTSD vs. controls |
| Prediction 6 | Transitions from Fear-dominant to Awe-dominant states (as defined by QUANT-EXP-1 attractor labels) correlate with measurable HRV spectral shift from LF-dominant to HF-dominant | HRV spectral analysis + soma-field state labelling instrument | Clinical transition cases |

Predictions 1–4 are testable with instrumentation available in clinical research
centres now. Prediction 5 requires specialised biophoton detection (available in approximately
a dozen research centres worldwide). Prediction 6 requires the prior development of a validated
soma-field state classification instrument — a prerequisite for large-scale empirical
work that is not yet available and is noted as the primary methodological gap in this
programme.

---

# Conclusion

The Soma-Field model describes a field of emotional dynamics on an attractor
manifold. This paper has argued that a possible physical substrate of that field
could involve three interlocking systems:

1. The **biotensegrity network** (fascia, connective tissue, interstitium under
   prestress) that provides the continuous mechanical medium through which the somatic
   wave $\mathbf{E}_\text{body}$ propagates globally and rapidly [@ingber1997;
   @ingber2003; @levin2002].

2. The **fascial interoceptive pathway** (type IV free nerve endings → lamina I →
   thalamus → insula) that contributes to the body-to-brain projection of somatic state
   [@schleip2003; @craig2003], and whose chronic remodelling under trauma — fascial
   armoring — is hypothesised to correlate with deep attractor basins.

3. The **bioelectric and biophotonic field** generated by the liquid crystalline
   living matrix and the cardiac electromagnetic environment [@ho1998; @popp2003;
   @mccratychildre2010], which is treated here as the best current physical candidate for
   the soma-field correlate itself.

The most empirically important bridge is Bridge 1: the proposed correspondence
between fascial stiffness and attractor depth. This makes testable a claim that
somatic therapists have long voiced — that trauma is held in the body, not only in
the mind — by asking whether elastography can measure tissue-level correlates of
modelled basin depth, and whether physical intervention changes those correlates.
The soma-field model predicts that large model barriers require quantum-adjacent
or high-temperature pathways; the fascial model predicts that analogous barriers may
be associated with measurable tissue-level changes. Whether these are the same
phenomenon at two levels of description remains an open empirical question.

Bridge 3 — therapist-client entrainment as a possible physical analogue of
attunement — connects this to the broader programme [@johnson2026b]. The
mathematics of attunement (two coupled soma-fields) now has a proposed physical correlate: fascial and
electromagnetic entrainment, to be tested for measurability, manipulability, and
outcome relevance.

This paper opens a research programme. The six predictions in §6 define the empirical
agenda. The formal soma-field model provides the theoretical frame. The three bodies
of literature reviewed here provide candidate biological grounding. Together they suggest
a foundation for a genuinely interdisciplinary field — one that does not require the
reader to choose between the body and the mathematics, because the mathematics is
about the body.

---

# References

Craig, A. D. (2003). Interoception: the sense of the physiological condition of the
body. *Current Opinion in Neurobiology*, 13(4), 500–505.
https://doi.org/10.1016/S0959-4388(03)00090-4

Garfinkel, S. N., Tiley, C., O'Keeffe, S., Harrison, N. A., Seth, A. K., & Critchley, H. D. (2016).
Discrepancies between dimensions of interoception in autism: Implications for emotion and anxiety.
*Biological Psychology*, *114*, 117–126. https://doi.org/10.1016/j.biopsycho.2015.12.003
https://doi.org/10.1016/j.neubiorev.2016.03.013

Ho, M.-W. (1998). *The Rainbow and the Worm: The Physics of Organisms*. World
Scientific.

Ingber, D. E. (1997). Tensegrity: the architectural basis of cellular
mechanotransduction. *Annual Review of Physiology*, 59, 575–599.
https://doi.org/10.1146/annurev.physiol.59.1.575

Ingber, D. E. (2003). Tensegrity II. How structural networks influence cellular
information processing networks. *Journal of Cell Science*, 116, 1397–1408.
https://doi.org/10.1242/jcs.00360

Johnson, A. (2026a). *Mathematical Co-identification: A Method for Structural Import
Across Scientific Domains*. Zenodo. https://doi.org/10.5281/zenodo.20287981

Johnson, A. (2026b). *The Soma-Field: A Wave-Based Model of Emotional Dynamics*. Zenodo. https://doi.org/10.5281/zenodo.20350515

Johnson, A. (2026c). *Quantum Topology and Trauma: From The Emperor's New Mind to a Testable Model of Attractor Reachability*. Zenodo. https://doi.org/10.5281/zenodo.20351230

Langevin, H. M., & Huijing, P. A. (2009). Communicating about fascia: history,
pitfalls, and recommendations. *International Journal of Therapeutic Massage &
Bodywork*, 2(4), 3–8.

Levin, S. M. (2002). The tensegrity-truss as a model for spine mechanics:
biotensegrity. *Journal of Mechanics in Medicine and Biology*, 2(3–4), 375–388.
https://doi.org/10.1142/S0219519402000472

McCraty, R., & Childre, D. (2010). Coherence: Bridging personal, social, and global
health. *Alternative Therapies in Health and Medicine*, 16(4), 10–24.

Oschman, J. L. (2016). *Energy Medicine: The Scientific Basis* (2nd ed.). Elsevier.

Popp, F. A. (2003). Properties of biophotons and their theoretical implications.
*Indian Journal of Experimental Biology*, 41(5), 391–402.

Rubik, B., Muehsam, D., Hammerschlag, R., & Jain, S. (2015). Biofield science and
healing: History, terminology, and concepts. *Global Advances in Health and
Medicine*, 4(Suppl), 8–14. https://doi.org/10.7453/gahmj.2015.038.suppl

Schleip, R. (2003). Fascial plasticity — a new neurobiological explanation: Part 1.
*Journal of Bodywork and Movement Therapies*, 7(1), 11–19.
https://doi.org/10.1016/S1360-8592(02)00067-0

van der Kolk, B. (2014). *The Body Keeps the Score: Brain, Mind, and Body in the
Healing of Trauma*. Viking.
