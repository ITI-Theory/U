# Layers: your claims beside [T]-Theory's

A layer is a small file of claims (`.usc`) that reads the model and adds to it, without changing it (ISS-142). A
claim either rests on a claim of the model (it then stands or falls with it: proved, open or refuted, as the kernel
computes) or is your own hypothesis (open until someone gives it a witness). Your claims stay your own layer, with
your own ids (`<layer>.<claim>`), never mixed into the papers'.

```
layer: my-reading
by: your name
claim past-in-the-room: Old events shape the present response, never the future.
  rests-on: P10.retarded
  why: why you read it so (optional)
claim my-idea: Something you think, not yet shown.
claim my-theorem: Something you can show.
  states: ∀ a b : Nat, 0 < b → a < a + b
  proof: by intro a b h; omega
```

A claim of your own may also say what it states, in Lean (`states:`, over the model: its definitions are open), and
give its witness (`proof:`, a Lean term or `by` tactics): the kernel checks it, so it is kernel-verified, or through
`sorry` a frontier, or on axioms of its own derived under assumptions. `disproof:` proves its negation instead
(refuted). A Lean error is reported at the line you wrote. These Lean lines take no `#` comments.

Check a layer: `python sherlock/usc.py layer layers/my-reading.usc` (or, in VS Code, USC: Check this Layer; in
Neovim, `:UscLayer`). It is compiled to Lean (`bld/layers/`) and each claim's state appears at its line. The ids a
claim can rest on are the model's (`bld/usc/model.json`, from `make -C sherlock export`); a wrong id is reported with
the nearest ones. It needs the model built (`lake build TTheory`). The browser (the Soma Machine) reads; an install
writes: this is the install's side.

`example-practitioner.usc` is an example, not a person: write yours beside it. `starter-method.usc` is where the
practitioners' tour ends: a method set against the field's terms, every kind of claim in it, ready to copy. A layer about your own life or your
clients belongs in your own private folder, not here: only the layers in this folder are shown in the browser (the
hall's map, LAYERS, FROM AN INSTALL); one checked from anywhere else is checked, never published.