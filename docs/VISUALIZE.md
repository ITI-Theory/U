# The `{{Visualize}}` macro

A picture is worth a thousand words, more so when maths is involved. In the
course book, **figures are declared in the text and drawn by code from the
equation they illustrate**. Nobody draws a physics figure by hand, and no image
generator draws one: the figure and the formula the reader sees come from the
same expression, and a figure can check a number the text quotes.

Origin: the author's concept chat (`Me/chats/notebooks/openstax-concept/`),
built on 5 Oct 2026 (ISS-041).

## Syntax

A paragraph that starts with the macro becomes a figure; the text after `}}`
is its caption (Markdown, maths allowed).

```
{{Visualize | context | primitive:concept | key=value; key=value }} Caption text.
```

EBNF:

```
figure     ::= macro caption
macro      ::= "{{" "Visualize" "|" context "|" kind "|" params "}}"
context    ::= label | "lean:" Module "." theorem
label      ::= ("sec:" | "eq:" | "ex:" | "pr:" | "ch:" | ...) name
kind       ::= primitive [ ":" concept ]
params     ::= [ param { ";" param } ]
param      ::= key "=" value          (* value: number, [a,b], "quoted text" *)
caption    ::= inline text            (* required *)
```

Example:

```
$$N(t) = N_0\,e^{-t/\tau}$$ {#eq:decay}

{{Visualize | eq:decay | function-plot:generic | f="exp(-x/tau)"; vary=tau:1,2,4; x=[0,10]; xlabel="time"; label=fig:decay }} The same law at three time constants.
```

## Rules (enforced; a violation fails the build)

1. **Context comes first.** The context must label something *earlier* in the
   document: a section, box or equation (`sec:`, `ex:`, `eq:` ...), or a Lean
   theorem `lean:Module.theorem` that exists in `paper/proofs/`. A figure
   always visualises something the reader has already met.
2. **Every figure has a caption.**
3. **Expressions are maths only.** Numpy functions (`sin`, `exp`, `sqrt`,
   `log10`, `where`, ...), `erf`, `erfc` and `normcdf` (the standard normal CDF), constants `pi`, `e`, `j` (the imaginary unit), the
   variables of the primitive (`x`, `y`, `E`), and parameters of the same
   macro. `^` means power. No attribute access, no builtins.
4. **No unknown parameters.** A misspelt key is an error, not a silent default.
5. **`expect_*` parameters are checks.** The renderer computes the quantity
   (an area, a slope, a flux, an eigenvalue, a probability) and fails if it
   differs from the number the text quotes (relative tolerance 0.2 %,
   `expect_tol=` to change).

## Layout parameters (all primitives)

`display=true` marks a figure as selected (see Which figures appear).

| key | meaning |
|---|---|
| `label=fig:name` | numbered figure, referable as `@fig:name` |
| `opener=true` | chapter banner: full text width, at most a third of the page (use a wide `aspect`) |
| `usm=<view>` | the Soma Machine view that shows the figure's concept (`level=stellar&dim=4`, as a tour's view): after the caption, "(in the Soma Machine: Stellar, 4D)", linked to the view (`usm-base`, default t-theory.org); checked by `make -C sherlock usm-links` |
| `width=70%` | width on the page |
| `height=40%` | height cap (percent of text height; default 32 % in the A4 book) |
| `aspect=1.6` | drawing width / height |
| `xlabel=`, `ylabel=`, `zlabel=` | axis labels |
| `legend=best\|below\|none` | legend placement (function plots) |
| `vary=name:v1,v2,...` | draw a family, one curve (or bar set, or point set) per value |

## Which figures appear

Every macro is drawn and checked, whether or not its figure is shown (ISS-051):
the manifest lists them all, so the figure library grows with the text. Document
metadata `visualize-show` decides what the reader sees:

| value | PDF | HTML |
|:--|:--|:--|
| `all` (default) | every figure | every figure |
| `selected` | only macros with `display=true` | `display=true` figures; the others collapsed under the equation ("Show figure") |
| `none` | the equation only | every figure collapsed under its equation |

A figure referred to in the text (`@fig:x`) should carry `display=true`, so the
reference resolves in `none` and `selected` outputs.

**HTML: one tab panel per equation.** In HTML, a display equation followed directly
by its figures (nothing else in between) becomes one panel, whatever
`visualize-show` says: EQUATION (first, and shown by default), FIGURES (each figure
drawn for it), LEAN (the declaration's statement, when a figure's context is
`lean:Module.name`) and READ MORE (a link to the section the equation sits in).
Radio buttons and CSS only, so it works without JavaScript. Figures with no
equation directly before them follow the table above. The PDF is unchanged.

**Outputs.** `render.py` writes each figure three ways beside the manifest:
`viz-<id>.png` (what the documents show), `viz-<id>.svg`, and `viz-<id>.csv`, the
numbers the figure was drawn from in long form (`axes, series, x, y, value`: each
line, point, bar or heatmap cell). The HTML tab panel links the SVG and the CSV.

**Sweep strips and "see it move".** A figure with `vary=` also gets
`viz-<id>-sweep.png`: the figure drawn once per value, side by side (four to a row),
each panel titled with its value and all on one y-scale, so the eye compares like
with like. The numeric checks (`expect_*`) and the marks of the main figure
(`value_at`, `tangent_at`, `sample_every`) stay with the main figure. A figure of
something that moves in time names the Soma Machine view that shows it moving:
`flock` (`#level=flock&lens=on&dim=8`), `energy-landscape` with the `soma` or
`neural` palette (`#voyage=landscape`), and `convolution` with `soma`
(`#voyage=score`). Both appear in HTML (the FIGURES tab, or under a figure) and
the strip in the figure library; the PDFs are unchanged, since print already
shows the family overlaid in one figure.

## Concepts (palettes)

`generic`, `wave`, `quantum`, `neural`, `soma`, `earth`, `cosmic`. The
concept styles the figure; it never changes what is drawn.

## Primitives

| primitive | draws | parameters | checks |
|---|---|---|---|
| `function-plot` | curves $y = f(x)$ | `f` (and `f2`, `f3`, ...; names `name`, `name2`), `x=[a,b]`, `var`, `y=[a,b]`, `logx`, `logy`, `tangent_at`, `value_at`, `sample_every`, `hline`, `vline` | `expect_slope` (at `tangent_at`), `expect_value` (at `value_at`), `expect_peak_x` (where the first curve peaks) |
| `area-under` | the area under $f$, optionally as strips | `f`, `x`, `from`, `to`, `n`, `rule=left\|mid\|right`, `hline`, `vline`, `note=false` (hide the area label) | `expect_area`, `expect_sum` |
| `log-scale` | named quantities on a powers-of-ten line | `items="atom=1e-10, cell=1e-5"`, `range=[lo,hi]` (exponents), `unit` | |
| `complex-plane` | points or poles $z$ | `points` (comma list of expressions), `names`, `conjugate`, `poles`, `arrows`, `unit_circle`, `radius` | |
| `vector-field` | arrows $(u, v)$ | `u`, `v`, `x`, `y`, `n`, `potential` (shaded), `circle=r` | `expect_flux`, `expect_circulation` (through the circle) |
| `contour-map` | a scalar field $f(x, y)$ | `f`, `x`, `y`, `levels`, `gradient` or `downhill` (arrows), `hline`, `vline` | |
| `energy-landscape` | a potential $U(x)$ with its valleys | `U`, `x`, `ball`, `barrier`, `y` | `expect_minima="x1,x2"`, `expect_barrier` |
| `eigen-transform` | a 2 x 2 matrix acting on the unit circle | `matrix="[[a,b],[c,d]]"` | `expect_eigen="l1,l2"` (ascending) |
| `distribution` | a density (with random draws) or discrete levels | `pdf`, `x`, `samples`, `seed`, `bins`, `shade=[a,b]`, `hline`, `vline`; or `levels`, `weight` (in `E`) | `expect_mean`, `expect_sd`, `expect_prob`, `expect_p0` |
| `spectrum` | a signal over time and its amplitude spectrum (FFT, Hann window) | `f` (in `t`), `x=[t0,t1]`, `n`, `show` (time drawn: a length from the start, or a window `[t0,t1]`), `fmax`, `peaks` (how many to label), `flabel` | `expect_peak` (frequency of the largest peak) |
| `convolution` | input, kernel $G$ (from $t = 0$) and output $G * u$, stacked | `input`, `kernel`, `x`, `n`, `input_label`, `kernel_label`, `output_label`, `hline`, `vline` (on the output) | `expect_max`, `expect_area` (of the output) |
| `flock` | a Vicsek flock: snapshots at low and high noise, and order (polarisation) against noise | `n`, `box`, `radius`, `v0`, `steps`, `seed`, `low`, `high`, `eta=[a,b]`, `points`, `curve_steps` | `expect_order_low`, `expect_order_high` (mean of the last fifth of the run) |
| `type-decomposition` | a whole split into typed parts (a product or sum of spaces), widths by dimension; optionally a second decomposition of the same whole, drawn with $\cong$ | `whole`, `parts="$M_4$=4, $P_3$=3"` (or names without dimensions: equal widths), `op=times\|plus\|oplus`, `unit`, `row_label`, `iso` (a second decomposition), `iso_label` | `expect_total` (the sum of the dimensions); with `iso`, the two totals must agree |
| `matrix-heatmap` | a matrix as a coloured grid; optionally a second matrix on the same colour scale (before and after) and their difference | `matrix="[[1,0.5],[0.5,1]]"` (entries may use the macro's parameters), `matrix2`, `titles="before, after"`, `diff=true`, `diff_title`, `rows`, `cols` (names), `values` (print the numbers; default for up to 8 x 8) | `expect_eigen` (ascending, first matrix), `expect_sum`, `expect_sum2` |
| `process-diagram` | named steps with arrows, in a cycle or a line | `steps="Observe, Hypothesise, Test"`, `layout=cycle\|line`, `loop=true` (a line that returns), `edges` (labels on the arrows, in order) | `expect_steps` |
| `data-points` | tabulated numbers from the text as points; a least-squares fit or the text's model curve to compare | `points="x:y, x:y"`, `yerr` (same order), `names` (point labels), `name`, `fit=none\|linear\|exp`, `f` (a model in `x`), `f_name`, `logx`, `logy`, `hline`, `vline` | `expect_slope` (of the fit; the rate for `exp`), `expect_intercept`, `expect_n` |

New primitives are added as one `draw_*` function in `lib/visualize/render.py`
and one entry in the `PRIMITIVES` table of `lib/format/visualize.lua`.

## How it is built

- `lib/format/visualize-reader.lua` (the Markdown reader: `from:` in the
  defaults file) wraps each macro as raw text before pandoc parses inlines,
  so quotes, `*` and `^` in parameters reach the filter unchanged. A macro
  read without it fails the build with a clear message.
- `lib/format/visualize.lua` (pandoc filter, before pandoc-crossref) parses
  the macro, enforces the rules above, replaces the paragraph with a figure
  `viz-<hash>.png` (the hash is of the drawing parameters, so editing a
  formula makes a new image) and writes every spec to a JSON manifest.
- `lib/visualize/render.py` reads the manifest and draws missing images (and
  re-runs every spec with checks). It is the only Python involved, and it
  only draws (BUILD.md rule 5).
- The project Makefile runs it between pandoc and LaTeX. Metadata:
  `visualize-manifest`, `visualize-src` (image path as the output sees it),
  `lean-root`.
- Images go to `bld/<project>/visualize/` and are never committed.
