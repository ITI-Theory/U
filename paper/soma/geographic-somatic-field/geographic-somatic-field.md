---
title: "The Geographic Somatic Field: Scale-Invariant Wave Propagation in Human Landscapes"
author: "Alistair Johnson"
orcid: "0009-0007-2194-0850"
institute: "Independent Researcher, Zurich, Switzerland"
date: "2026"
lang: en-GB
abstract: |
  We model how the same Green's function equation used for neural field
  propagation at the biological scale ($10^{-1}$ m) can also represent the propagation
  of cultural and biological patterns through geographic substrates at the societal
  scale ($10^3$–$10^5$ m). Two worked examples from the Thames Valley, United
  Kingdom, are presented: the spread of Estuary English as a structural contagion
  wave through a coupled population, and the formation and migration of ring-necked
  parakeet murmurations as an active-matter velocity field. Both phenomena occupy
  Scales 8–10 of the Universal Somatic Field's catalogue (P11) and are represented by the
  same $(\nabla^2 + k^2)G = -\delta$ propagator form with substrate-appropriate
  boundary conditions. The Thames Valley acts as a geographic wave-guide: its
  north-south topographic boundaries (Chilterns, North Downs) channel propagation
  along the east-west axis, selecting which patterns can survive long-range
  transmission and which decay. A third example — the Klöntalersee basin in Glarus,
    Switzerland — models the parabolic resonator structure of a glacially
  carved valley as an acoustic Green's function evaluator at the geological scale
  (geological in kind; the basin itself is about 3 km long). A sketch at the regional scale
  reads migration along a route as a propagating front, a model of flows only, with the
  test real crossing counts could give it. The framework extends the Universal Somatic Field to geography as a
  modelling exercise: the same formal operator can be evaluated wherever fields
  propagate through bounded media, but substrate equivalence remains a hypothesis.
ai-use: |
  During the preparation of this work the author used GitHub Copilot (in Visual Studio Code) in order to edit
  and check the text, format the citations and check each reference against Crossref and draw the figures from
  the paper's own equations, and Google Search's AI Mode and NotebookLM in order to discuss and test the ideas
  while developing them. After using these tools, the author reviewed and edited the content as needed and takes
  full responsibility for the content of the published article.
ai-use-status: draft   # ISS-137: Copilot's draft from Sherlock's evidence (make -C sherlock ai-use); the author approves
---


# Introduction

The Universal Somatic Field [@johnsonzsf2026] formalises a scale-indexed Helmholtz
Green's function equation:

{{Eq master-helmholtz | where=none; tag=1}}

{{Visualize | introduction | function-plot:wave | f="cos(k*x)/(4*pi*x)"; vary=k:1,2,4; x=[0.2,10]; xlabel="separation $|x-x'|$"; ylabel="$\mathrm{Re}\,G$" }} The real part of the free-space Green's function, equation (1), at three illustrative wavenumbers $k$: an oscillation whose envelope decays as $1/|x-x'|$ — the same propagator form this paper evaluates at Scales 7-10 with geography-specific boundary conditions.

for field propagation at {{Val levels | form=word}} scale levels from quantum foam to the observable
universe. Scales 7–9 on the USF dial correspond to animal swarms, human
organisms, and societal-scale dynamics. This paper presents worked examples at
exactly these scales, drawn from human geography.

The USF theorem supplies a formal scale-indexed equation; applying it to
geographic substrates is a modelling hypothesis to be tested
[@johnsonzsf2026, §2]. The question is what the physical substrate,
propagator, and boundary conditions look like at each scale, and whether the
model predictions match observable patterns. Two examples from the same geographic corridor (the
Thames Valley, England) and one from the Swiss Alps are examined, with a sketch at the regional
scale: migration along a route as a propagating front (§2.5).

---

# The Thames Valley as a Geographic Wave-Guide

## 2.1  The Substrate

A wave-guide is a physical medium whose boundary conditions preferentially
support certain propagation modes and suppress others. A metal microwave
wave-guide, an optical fibre, and a submarine canyon are all wave-guides at
different scales. The Thames Valley between Heathrow Airport and central London
is a geographic wave-guide between Scale 9 (society and city, $10^3$ m) and Scale 10
(geological, $10^5$ m): its length, some 30 km, is $10^{4.5}$ m.

Its boundary conditions are:
- **North wall**: the Chiltern Hills, rising 200–260 m above the valley floor,
  extending from Oxfordshire to Hertfordshire
- **South wall**: the North Downs, rising 150–250 m, extending from Surrey
  to Kent
- **Corridor**: the valley floor along the Thames, 20–40 km wide, containing
  the highest population density in the United Kingdom outside central London

The Green's function of the corridor selects which propagation modes survive.
In a corridor of width $a$ the $n$-th transverse mode travels along it only when its
wavelength is below $2a/n$; above that it is cut off and decays within a few
kilometres. So short patterns are the ones the valley channels east and west with
low loss, and patterns longer than about twice the width (here some 60 km) die away:
the walls hold what fits between them.

## 2.2  Estuary English: A Structural Contagion Wave

Estuary English is a phonological variety characterised by TH-fronting
('th' → 'f'), T-glottalling ('bottle' → 'bo'le'), and L-vocalisation
('milk' → 'miuk'). It has been documented propagating outward from the Thames
Estuary since the late twentieth century, moving both geographically along
transport corridors and socially upward through the class hierarchy.

On the USF model, this is a **structural contagion wave**: a pattern propagating
through a coupled population substrate. Define a population of $N$ speakers,
each with a phonological state $s_i \in \{0,1\}$ (0 = RP, 1 = Estuary). The
update probability:

$$P(s_i \to 1) = \sigma\!\left(\sum_j G_{ij} \cdot s_j - \theta\right) \tag{2}$$

{{Visualize | estuary-english-a-structural-contagion-wave | function-plot:soma | f="1/(1+exp(-(x-theta)))"; vary=theta:-2,0,2; x=[-6,6]; xlabel="social input $\sum_j G_{ij}s_j$"; ylabel="$P(s_i\to1)$" }} The sigmoid update rule above at three illustrative prestige thresholds $\theta$: a speaker adopts Estuary English with high probability once the weighted social input from already-Estuary neighbours clears the threshold — raising $\theta$ shifts the step to the right.

where $G_{ij}$ is the social interaction kernel (how frequently speakers $i$
and $j$ encounter one another), $\theta$ is a social prestige threshold, and
$\sigma$ is a sigmoid function.

This is a **social Hopfield network** with the Thames Valley Green's function
as its propagator. The corridor's geometry selects which phonological modes
propagate: variants associated with high-interaction-rate relay nodes
(Heathrow, Staines, Richmond, central London) propagate with low loss; variants
without these relay stations decay. Reported outward diffusion along rail and motorway corridors is modelled here
as a diffusion constant set by the interaction frequency at those nodes; the
numerical value is an empirical parameter, not derived by the present paper.

**Equation parameters:** $k \approx 10^{-3}$ m$^{-1}$ (social interaction
radius $\sim 1$ km); boundary conditions: Chilterns (north), North Downs
(south), class prestige gradient (asymmetric coupling in the social dimension);
$N \approx 10^6$ (Greater London population); $N$ (mind matrix) = cultural
attractor count.

## 2.3  Ring-Necked Parakeets: An Active-Matter Velocity Field

The ring-necked parakeet (*Psittacula krameri*) is now one of the most visible
introduced parrot species in Britain, with a population commonly estimated in
the tens of thousands and concentrated in the Thames Valley west of London.
Their pre-roost murmurations above the
Staines and King George VI reservoirs are large-scale collective phenomena
exhibiting the same global coherence as starling murmurations: fluid,
topologically connected shapes with no central controller.

On the USF model, this is **Scale 8** (Animal Swarms, P11's catalogue): the regime where
discrete agents dissolve into a continuous active-matter velocity field.
The governing equation is the Toner-Tu model:

$$\frac{\partial \mathbf{v}}{\partial t} + \lambda(\mathbf{v}\cdot\nabla)\mathbf{v}
= -\nabla P + D_T \nabla^2\mathbf{v} + \eta\hat{\mathbf{n}} \tag{3}$$

{{Visualize | ring-necked-parakeets-an-active-matter-velocity-field | flock:earth | n=400; box=10; radius=1; v0=0.03; steps=500; seed=4; low=0.5; high=4.0; eta=[0.25,5.5]; points=10; curve_steps=300; expect_order_low=0.99; expect_order_high=0.17; expect_tol=0.005 }} The generic Vicsek active-matter model behind equation (3) — not a simulation of the Staines/King George VI reservoir geometry or the actual flock size: each simulated agent steers towards its neighbours' average heading with some random error. Left: low noise gives a coherent, ordered flock. Centre: high noise gives a disordered swarm. Right: order against noise, checked at the two illustrative settings shown.

where $\mathbf{v}$ is the local velocity field, $P$ an effective pressure
preventing overlap, and $\hat{\mathbf{n}}$ the local orientation field. The
formation shape emerges from the Green's function of the alignment propagation
with the reservoir geometry as boundary conditions.

The Heathrow/Staines reservoir complex acts as a **geographic resonator**: flat
water surfaces provide low-turbulence updrafts; surrounding industrial
infrastructure supplies the thermal gradients the birds exploit. The roost
trajectories are the resonant modes of the active-matter Green's function
evaluated under these boundary conditions. No individual bird stores the
formation shape; it is the field's configuration.

**Equation parameters:** $k \sim r_\text{align}^{-1}$ (alignment radius
$\approx 7$ m for parakeets); boundary: reservoir perimeter and surrounding
vegetation; $N$ = flock size ($\sim 10^4$ at peak roost).

## 2.4  The Same Equation: Two Scales, One Corridor

Both Estuary English (between Scales 9 and 10, $10^{4.5}$ m) and the parakeet murmuration
(Scale 8, the swarm: birds $10^0$–$10^1$ m apart, the formation $10^2$ m across) are modelled by equation (1) with different
wavenumbers and boundary conditions:

| Feature | Estuary English | Parakeet murmuration |
|---|---|---|
| Scale | 9 to 10 (societal; ~30 km) | 8 (animal swarm; the formation ~100 m) |
| Characteristic length | ~30 km propagation | ~100 m formation |
| Physical agents | Individual speakers | Individual birds |
| State variable | Phonological variant $s_i$ | Velocity vector $\mathbf{v}_i$ |
| Propagator | Social interaction kernel $G_{ij}$ | Alignment force kernel |
| Global pattern | Isogloss wave front | Flock formation shape |
| Boundary conditions | Chilterns/North Downs + prestige gradient | Reservoir perimeter + thermal gradient |
| Mind matrix | Cultural attractors | Swarm intelligence (distributed) |

The Thames Valley is treated as selecting and amplifying both patterns by the same mechanism:
its topographic boundary conditions channel propagation along the east-west
axis and suppress transverse modes. The substrate-specific details remain
different; the comparison is at the level of the propagator form, $k$, and the
physical interpretation of $G$.

*The equation has not changed. Only the substrate has.*

## 2.5  Migration as a Propagating Front

The corridor's mechanism does not depend on what moves along it. Equation (1) can be
evaluated one step further out, at the regional scale ($10^5$–$10^6$ m, beyond Scale 9's
city), for flows of people along a migration route: a corridor of coasts, crossings and
transit hubs, as the Thames Valley is a corridor of towns. This is a model of flows, never
a claim about people: the field's amplitude is a density of movements along a route, and
the model says nothing about who moves, why, or what any policy should be.

**The substrate and the source.** Let $\rho(x,t)$ be the density of movements per unit
length of the route and $J(x,t)$ the change at its origin that sets them going (a conflict,
a failed harvest, a crossing opened or closed). The response along the route is $G$
convolved with $J$, as in equation (1). Coasts, borders and controlled crossings are the
boundary conditions: they play the part the Chilterns and the North Downs play in §2.1, and
select which modes the route carries.

**Two regimes, one equation.** The programme reads its master equation by regime
[@johnsonzsf2026]. In its time-dependent form a change at the origin with frequency $\omega$
faster than the route's own frequency $kv$ ($v$ the speed at which movements travel along
the route, $1/k$ the reach of a steady pressure) travels down the corridor as a front: the
oscillating reading, which equation (1) writes. A slower change is screened: the same
equation with $-\kappa^2$ in place of $+k^2$, $\kappa^2 = k^2 - \omega^2/v^2$, felt only within
about $1/\kappa$ of its source. A sudden change sends a front down the route; a slow one
raises the level near the origin and fades with distance.

**Closures as boundaries.** A closed crossing enters the model as a reflecting boundary, not
as the removal of the source. The front that meets it is reflected, and where the corridor
branches, part of it continues into the neighbouring route. So the model predicts that
closing one route raises the flow on the routes beside it, after a delay of about the
branch's length divided by $v$: a displacement between routes, not a fall in the total,
since the source is unchanged.

**What data could test.** The observable is the published monthly count of crossings by
route. The model's two numbers per route, $k$ and $v$, would be fitted on one period and the
response to a later change predicted. Until such a fit is made this section is a modelling
sketch, not a result; a paper of its own would follow only if the fit shows something. The
coordination of many agents through a shared propagator is treated as a design problem in
related work [@johnsonswarm2026]; here the propagator is only read, never used to steer
anyone.

---

# The Klöntalersee: A Parabolic Acoustic Resonator

The Klöntalersee is a glacially carved lake in Canton Glarus, eastern
Switzerland. Its geometry approximates a parabolic bowl — approximately 3 km
long, 0.5 km wide — with near-vertical limestone walls rising 1,000 m on the
south side (the Glärnisch massif). The north side descends more gradually toward
the Glarus valley floor.

Geological in kind (Scale 10 in P11's catalogue) though $10^{3.5}$ m long, the lake basin is a **natural acoustic
Green's function evaluator**. A parabolic boundary reflects incoming waves and
focuses them at the focal point of the parabola. Acoustic measurements in such
valleys consistently show anomalously long reverberation times compared to
open terrain — the boundary conditions confine the acoustic field and sustain
resonant modes that would otherwise decay.

The Glarus Hauptüberschiebung (Glarus Overthrust), the UNESCO World Heritage
geological formation immediately adjacent to the lake, provides the tectonic
counterpart: older Verrucano units rest above younger flysch, with tens of
kilometres of northward transport recorded. This is not a literal seismic wave;
it is a long-timescale deformation record that can be compared with the same
Green's-function language at Scale 10 (geological; the overthrust's tens of kilometres, $10^{4}$–$10^{5}$ m).

**Equation parameters:** acoustic: $k = \omega/c_\text{air} \approx 2\pi f/340$
m$^{-1}$ (e.g., $f=100$ Hz: $k \approx 1.8$ m$^{-1}$); seismic: $k = \omega/v_P$
($v_P \approx 6000$ m/s); boundary: valley walls (limestone, high acoustic
impedance); $N$ (mind matrix) = crustal stress mode count.

Both the acoustic resonator and the seismic record are instantiations of the
same Green's function equation with different wavenumber $k$ and different
physical interpretation of "source" and "response."

---

# Discussion

## 4.1  Geographic Boundary Conditions as Scale Selectors

The central insight of this paper is that geographic features function as
boundary conditions on the Green's function equation at Scales 8–10. Mountain
ranges, valley floors, coastlines, and reservoir complexes select which
propagation modes survive long-range transmission. This is a proposed shared boundary-condition formalism; substrate equivalence remains a modelling assumption.

The implications for cultural geography are direct. The propagation of
languages, species ranges, technological adoption curves, and disease vectors
can be tested against equation (1) evaluated under the boundary conditions of
the underlying geographic substrate. The model predicts that the rate and
direction of propagation depend jointly on the landscape Green's function and
the intrinsic properties of the propagating pattern.

## 4.2  Relation to the Universal Somatic Field

This paper adds Scales 8–10 to the USF's empirical base. The existing papers
in this collection establish the framework at Scale 5 (cellular/neural),
Scale 6 (brain/CEMI), Scale 7 (organism), and Scales 13–20 (stellar to
cosmological), in P11's catalogue. The geographic scale (8–10) was the missing middle — the regime
where biological agents aggregate into collective phenomena and where physical
geography provides the boundary conditions.

The USF framework's proposal — that the same equation can be evaluated across
{{Val levels | form=word}} scale levels — receives illustrative geographic cases here.
The Thames Valley corridor is not a special case; it is a particularly
legible one. The same physics operates in every geographic feature. The
parabolic bowl of the Klöntalersee, the Thames Valley wave-guide, and the
Himalayan watershed are all Green's function evaluators at different scales,
with different $k$ values and different physical substrates.

## 4.3  Neurodivergent Pattern Recognition

The proposed identification of structural similarity across widely different scales —
parakeet murmurations and dialect spread in the same geographic corridor,
modelled by the same equation — is an example of the cross-domain pattern
recognition that characterises atypical cognitive profiles (ASC Level 2, ADHD)
as described in the companion paper on the pre-verbal manifold [@johnsonpreverbal2026].

Neurotypical processing compresses the high-dimensional state of perception
into a low-dimensional narrative, discarding cross-domain structural parallels
as noise. Less-compressing processing retains these parallels as signal.
The connection between a dialect wave and a bird swarm is not obvious to
sequential, narrative-linear processing; it is immediate to field-theoretic,
parallel processing. In the companion model this is represented as a parameter setting in the FM-HN
architecture [@johnsonlimbic2026]; it remains an interpretive hypothesis.

---

# Conclusion

The Thames Valley supports two simultaneous examples that can be modelled as
scale-invariant field propagation: Estuary English as a structural contagion
wave between Scales 9 and 10, and ring-necked parakeet murmurations as an active-matter
velocity field at Scale 8. Both are represented by the Green's function of the valley's geographic
wave-guide, evaluated at their respective wavenumbers. The Klöntalersee basin
provides a third example at Scale 10: a parabolic acoustic resonator beside a
deformation record of some ten million years (section 3: not a literal seismic wave).

In all three cases, the formal operator is the same. The substrate, the
wavenumber, and the physical interpretation of source and response differ.

The geographic somatic field is not a new theory. It is the Universal Somatic
Field evaluated at geographic boundary conditions. The field model is always
available; the geography makes the boundary conditions visible.

---

# References

::: {#refs}
:::

---
nocite: |
  @johnsonzsf2026
  @johnsonlimbic2026
  @johnsonpreverbal2026
...
