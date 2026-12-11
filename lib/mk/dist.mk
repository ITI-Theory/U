# dist.mk -- distribution copy rules
# GENERATED from Dist/PAPERS.yaml by paper/scripts/generate_mk.py
# DO NOT EDIT -- run: make generate

# Candidate build inputs adopted from PAPERS.yaml at generation time.
REGISTRY_PAPER_TARGETS := main quantum method synthesis substrate book pov tensor music temporal zsf exp limbic osqft intqft geo gestalt preverbal swarm usf cosconst darkmatter phenomena g2break pathsens sh1 film demo-case lean-appendix omnibus-a4
REGISTRY_PAPER_ROYAL_TARGETS := omnibus-royal
REGISTRY_FRACTAL_PREREQUISITES := 
REGISTRY_FRACTAL_TARGETS := fractal-thesis vol1 vol2 vol3 evolution book-gateway book-physics book-neuroscience book-clinical-psychology book-computer-science book-formal-mathematics book-consciousness book-complex-systems book-music-arts book-geophysics book-social-science book-economics book-law book-ppe book-psychiatry-asd

.PHONY: dist-papers papers-royal ttheory zenodo zenodo-papers zenodo-ttheory nlm nlm-papers nlm-ttheory lulu stuff dist manifest

dist-papers: registry-papers
	cp -f $(PAPERS_BLD)/soma-field-paper.pdf                         $(DIST)/papers/soma-field-paper.pdf
	cp -f $(PAPERS_BLD)/quantum-soma-penrose.pdf                     $(DIST)/papers/quantum-soma-penrose.pdf
	cp -f $(PAPERS_BLD)/mathematical-co-identification.pdf           $(DIST)/papers/mathematical-co-identification.pdf
	cp -f $(PAPERS_BLD)/soma-field-synthesis.pdf                     $(DIST)/papers/soma-field-synthesis.pdf
	cp -f $(PAPERS_BLD)/soma-physical-substrate.pdf                  $(DIST)/papers/soma-physical-substrate.pdf
	cp -f $(PAPERS_BLD)/soma-field-book.pdf                          $(DIST)/papers/soma-field-book.pdf
	cp -f $(PAPERS_BLD)/soma-field-patient-pov.pdf                   $(DIST)/papers/soma-field-patient-pov.pdf
	cp -f $(PAPERS_BLD)/the-tensor.pdf                               $(DIST)/papers/the-tensor.pdf
	cp -f $(PAPERS_BLD)/music-affect-dynamics.pdf                    $(DIST)/papers/music-affect-dynamics.pdf
	cp -f $(PAPERS_BLD)/soma-temporal-dynamics.pdf                   $(DIST)/papers/soma-temporal-dynamics.pdf
	cp -f $(PAPERS_BLD)/zoomable-somatic-field.pdf                   $(DIST)/papers/zoomable-somatic-field.pdf
	cp -f $(PAPERS_BLD)/experimental-validation.pdf                  $(DIST)/papers/experimental-validation.pdf
	cp -f $(PAPERS_BLD)/missing-limbic-layer.pdf                     $(DIST)/papers/missing-limbic-layer.pdf
	cp -f $(PAPERS_BLD)/usf-euclidean-qft.pdf                        $(DIST)/papers/P14-usf-euclidean-qft.pdf
	cp -f $(PAPERS_BLD)/usf-interacting-qft.pdf                      $(DIST)/papers/P15-usf-interacting-qft.pdf
	cp -f $(PAPERS_BLD)/geographic-somatic-field.pdf                 $(DIST)/papers/geographic-somatic-field.pdf
	cp -f $(PAPERS_BLD)/gestalt-field-dynamics.pdf                   $(DIST)/papers/gestalt-field-dynamics.pdf
	cp -f $(PAPERS_BLD)/preverbal-manifold.pdf                       $(DIST)/papers/preverbal-manifold.pdf
	cp -f $(PAPERS_BLD)/swarm-propagator.pdf                         $(DIST)/papers/swarm-propagator.pdf
	cp -f $(PAPERS_BLD)/universal-somatic-field.pdf                  $(DIST)/papers/universal-somatic-field.pdf
	cp -f $(PAPERS_BLD)/cosmological-constant-derivation.pdf         $(DIST)/papers/cosmological-constant-derivation.pdf
	cp -f $(PAPERS_BLD)/dark-matter-spatial-vacuum.pdf               $(DIST)/papers/dark-matter-spatial-vacuum.pdf
	cp -f $(PAPERS_BLD)/ttheory-phenomena.pdf                        $(DIST)/papers/ttheory-phenomena.pdf
	cp -f $(PAPERS_BLD)/g2-symmetry-breaking.pdf                     $(DIST)/papers/g2-symmetry-breaking.pdf
	cp -f $(PAPERS_BLD)/path-sensitive-transitions.pdf               $(DIST)/papers/path-sensitive-transitions.pdf
	cp -f $(PAPERS_BLD)/sherlock-compiler.pdf                        $(DIST)/papers/sherlock-compiler.pdf
	cp -f $(PAPERS_BLD)/compose-once-play-live.pdf                   $(DIST)/papers/compose-once-play-live.pdf
	cp -f $(PAPERS_BLD)/SFT-DEMO-CASE.pdf                            $(DIST)/papers/SFT-DEMO-CASE.pdf
	cp -f $(PAPERS_BLD)/lean-proofs-appendix.pdf                     $(DIST)/papers/lean-proofs-appendix.pdf
	cp -f $(PAPERS_BLD)/omnibus-a4.pdf                               $(DIST)/papers/omnibus-a4.pdf

papers-royal: registry-papers-royal
	cp -f $(PAPERS_BLD)/omnibus-royal.pdf                            $(DIST)/papers/omnibus-royal.pdf

ttheory: registry-fractal
	cp -f $(BOOKS_BLD)/ttheory-omnibus.pdf                           $(DIST)/papers/ttheory-omnibus.pdf
	cp -f $(BOOKS_BLD)/ttheory-vol1.pdf                              $(DIST)/papers/ttheory-vol1.pdf
	cp -f $(BOOKS_BLD)/ttheory-vol2.pdf                              $(DIST)/papers/ttheory-vol2.pdf
	cp -f $(BOOKS_BLD)/ttheory-vol3.pdf                              $(DIST)/papers/ttheory-vol3.pdf
	cp -f $(BOOKS_BLD)/booklet-gateway.pdf                           $(DIST)/papers/ttheory-cheatsheet.pdf
	cp -f $(BOOKS_BLD)/book-evolution.pdf                            $(DIST)/papers/book-evolution.pdf
	cp -f $(BOOKS_BLD)/book-gateway.pdf                              $(DIST)/papers/book-gateway.pdf
	cp -f $(BOOKS_BLD)/book-physics.pdf                              $(DIST)/papers/book-physics.pdf
	cp -f $(BOOKS_BLD)/book-neuroscience.pdf                         $(DIST)/papers/book-neuroscience.pdf
	cp -f $(BOOKS_BLD)/book-clinical-psychology.pdf                  $(DIST)/papers/book-clinical-psychology.pdf
	cp -f $(BOOKS_BLD)/book-computer-science.pdf                     $(DIST)/papers/book-computer-science.pdf
	cp -f $(BOOKS_BLD)/book-formal-mathematics.pdf                   $(DIST)/papers/book-formal-mathematics.pdf
	cp -f $(BOOKS_BLD)/book-consciousness.pdf                        $(DIST)/papers/book-consciousness.pdf
	cp -f $(BOOKS_BLD)/book-complex-systems.pdf                      $(DIST)/papers/book-complex-systems.pdf
	cp -f $(BOOKS_BLD)/book-music-arts.pdf                           $(DIST)/papers/book-music-arts.pdf
	cp -f $(BOOKS_BLD)/book-geophysics.pdf                           $(DIST)/papers/book-geophysics.pdf
	cp -f $(BOOKS_BLD)/book-social-science.pdf                       $(DIST)/papers/book-social-science.pdf
	cp -f $(BOOKS_BLD)/book-economics.pdf                            $(DIST)/papers/book-economics.pdf
	cp -f $(BOOKS_BLD)/book-law.pdf                                  $(DIST)/papers/book-law.pdf
	cp -f $(BOOKS_BLD)/book-ppe.pdf                                  $(DIST)/papers/book-ppe.pdf
	cp -f $(BOOKS_BLD)/book-psychiatry-asd.pdf                       $(DIST)/papers/book-psychiatry-asd.pdf

zenodo-papers: registry-papers
	cp -f $(PAPERS_BLD)/soma-field-paper.pdf                         $(DIST)/zenodo/P1-soma-field-paper.pdf
	cp -f $(PAPERS_BLD)/quantum-soma-penrose.pdf                     $(DIST)/zenodo/P2-quantum-soma-penrose.pdf
	cp -f $(PAPERS_BLD)/mathematical-co-identification.pdf           $(DIST)/zenodo/P3-mathematical-co-identification.pdf
	cp -f $(PAPERS_BLD)/soma-field-synthesis.pdf                     $(DIST)/zenodo/P4-soma-field-synthesis.pdf
	cp -f $(PAPERS_BLD)/soma-physical-substrate.pdf                  $(DIST)/zenodo/P5-soma-physical-substrate.pdf
	cp -f $(PAPERS_BLD)/soma-field-book.pdf                          $(DIST)/zenodo/P6-soma-field-book.pdf
	cp -f $(PAPERS_BLD)/soma-field-patient-pov.pdf                   $(DIST)/zenodo/P7-soma-field-patient-pov.pdf
	cp -f $(PAPERS_BLD)/the-tensor.pdf                               $(DIST)/zenodo/P8-the-tensor.pdf
	cp -f $(PAPERS_BLD)/music-affect-dynamics.pdf                    $(DIST)/zenodo/P9-music-affect-dynamics.pdf
	cp -f $(PAPERS_BLD)/soma-temporal-dynamics.pdf                   $(DIST)/zenodo/P10-soma-temporal-dynamics.pdf
	cp -f $(PAPERS_BLD)/zoomable-somatic-field.pdf                   $(DIST)/zenodo/P11-zoomable-somatic-field.pdf
	cp -f $(PAPERS_BLD)/experimental-validation.pdf                  $(DIST)/zenodo/P12-experimental-validation.pdf
	cp -f $(PAPERS_BLD)/missing-limbic-layer.pdf                     $(DIST)/zenodo/P13-missing-limbic-layer.pdf
	cp -f $(PAPERS_BLD)/usf-euclidean-qft.pdf                        $(DIST)/zenodo/P14-usf-euclidean-qft.pdf
	cp -f $(PAPERS_BLD)/usf-interacting-qft.pdf                      $(DIST)/zenodo/P15-usf-interacting-qft.pdf
	cp -f $(PAPERS_BLD)/geographic-somatic-field.pdf                 $(DIST)/zenodo/P16-geographic-somatic-field.pdf
	cp -f $(PAPERS_BLD)/gestalt-field-dynamics.pdf                   $(DIST)/zenodo/P17-gestalt-field-dynamics.pdf
	cp -f $(PAPERS_BLD)/preverbal-manifold.pdf                       $(DIST)/zenodo/P18-preverbal-manifold.pdf
	cp -f $(PAPERS_BLD)/swarm-propagator.pdf                         $(DIST)/zenodo/P19-swarm-propagator.pdf
	cp -f $(PAPERS_BLD)/universal-somatic-field.pdf                  $(DIST)/zenodo/P20-universal-somatic-field.pdf
	cp -f $(PAPERS_BLD)/cosmological-constant-derivation.pdf         $(DIST)/zenodo/P21-cosmological-constant-derivation.pdf
	cp -f $(PAPERS_BLD)/dark-matter-spatial-vacuum.pdf               $(DIST)/zenodo/P22-dark-matter-spatial-vacuum.pdf
	cp -f $(PAPERS_BLD)/ttheory-phenomena.pdf                        $(DIST)/zenodo/P23-ttheory-phenomena.pdf
	cp -f $(PAPERS_BLD)/g2-symmetry-breaking.pdf                     $(DIST)/zenodo/P24-g2-symmetry-breaking.pdf
	cp -f $(PAPERS_BLD)/path-sensitive-transitions.pdf               $(DIST)/zenodo/P25-path-sensitive-transitions.pdf
	cp -f $(PAPERS_BLD)/sherlock-compiler.pdf                        $(DIST)/zenodo/SH1-sherlock-compiler.pdf
	cp -f $(PAPERS_BLD)/compose-once-play-live.pdf                   $(DIST)/zenodo/P26-compose-once-play-live.pdf
	cp -f $(PAPERS_BLD)/omnibus-a4.pdf                               $(DIST)/zenodo/C1v2-omnibus.pdf

zenodo-ttheory: registry-fractal
	cp -f $(BOOKS_BLD)/ttheory-omnibus.pdf                           $(DIST)/zenodo/C2-ttheory-fractal-programme.pdf

zenodo: zenodo-papers zenodo-ttheory

nlm-papers: dist-papers
	cp -f $(DIST)/papers/omnibus-a4.pdf                              $(DIST)/nlm-min/01-omnibus-v2.pdf
	cp -f $(DIST)/papers/soma-field-paper.pdf                        $(DIST)/nlm-max/P01-soma-field.pdf
	cp -f $(DIST)/papers/quantum-soma-penrose.pdf                    $(DIST)/nlm-max/P02-quantum-penrose.pdf
	cp -f $(DIST)/papers/mathematical-co-identification.pdf          $(DIST)/nlm-max/P03-mathematical-co-identification.pdf
	cp -f $(DIST)/papers/soma-field-synthesis.pdf                    $(DIST)/nlm-max/P04-synthesis.pdf
	cp -f $(DIST)/papers/soma-physical-substrate.pdf                 $(DIST)/nlm-max/P05-physical-substrate.pdf
	cp -f $(DIST)/papers/soma-field-book.pdf                         $(DIST)/nlm-max/P06-field-book.pdf
	cp -f $(DIST)/papers/soma-field-patient-pov.pdf                  $(DIST)/nlm-max/P07-patient-pov.pdf
	cp -f $(DIST)/papers/the-tensor.pdf                              $(DIST)/nlm-max/P08-the-tensor.pdf
	cp -f $(DIST)/papers/music-affect-dynamics.pdf                   $(DIST)/nlm-max/P09-music-affect.pdf
	cp -f $(DIST)/papers/soma-temporal-dynamics.pdf                  $(DIST)/nlm-max/P10-temporal-dynamics.pdf
	cp -f $(DIST)/papers/zoomable-somatic-field.pdf                  $(DIST)/nlm-max/P11-zoomable-field.pdf
	cp -f $(DIST)/papers/experimental-validation.pdf                 $(DIST)/nlm-max/P12-experimental-validation.pdf
	cp -f $(DIST)/papers/missing-limbic-layer.pdf                    $(DIST)/nlm-max/P13-missing-limbic-layer.pdf
	cp -f $(DIST)/papers/P14-usf-euclidean-qft.pdf                   $(DIST)/nlm-max/P14-euclidean-qft.pdf
	cp -f $(DIST)/papers/P15-usf-interacting-qft.pdf                 $(DIST)/nlm-max/P15-interacting-qft.pdf
	cp -f $(DIST)/papers/geographic-somatic-field.pdf                $(DIST)/nlm-max/P16-geographic-field.pdf
	cp -f $(DIST)/papers/gestalt-field-dynamics.pdf                  $(DIST)/nlm-max/P17-gestalt-dynamics.pdf
	cp -f $(DIST)/papers/preverbal-manifold.pdf                      $(DIST)/nlm-max/P18-preverbal-manifold.pdf
	cp -f $(DIST)/papers/swarm-propagator.pdf                        $(DIST)/nlm-max/P19-swarm-propagator.pdf
	cp -f $(DIST)/papers/universal-somatic-field.pdf                 $(DIST)/nlm-max/P20-universal-somatic-field.pdf
	cp -f $(DIST)/papers/cosmological-constant-derivation.pdf        $(DIST)/nlm-max/P21-cosmological-constant.pdf
	cp -f $(DIST)/papers/dark-matter-spatial-vacuum.pdf              $(DIST)/nlm-max/P22-dark-matter-spatial-vacuum.pdf
	cp -f $(DIST)/papers/ttheory-phenomena.pdf                       $(DIST)/nlm-max/P23-ttheory-phenomena.pdf
	cp -f $(DIST)/papers/g2-symmetry-breaking.pdf                    $(DIST)/nlm-max/P24-g2-symmetry-breaking.pdf
	cp -f $(DIST)/papers/path-sensitive-transitions.pdf              $(DIST)/nlm-max/P25-path-sensitive-transitions.pdf
	cp -f $(DIST)/papers/lean-proofs-appendix.pdf                    $(DIST)/nlm-max/05-lean-proofs-appendix.pdf
	cp -f $(DIST)/papers/omnibus-a4.pdf                              $(DIST)/nlm-max/01-omnibus-v2.pdf

nlm-ttheory: ttheory
	cp -f $(DIST)/papers/ttheory-omnibus.pdf                         $(DIST)/nlm-min/02-ttheory-fractal-programme.pdf
	cp -f $(DIST)/papers/ttheory-omnibus.pdf                         $(DIST)/nlm-max/02-fractal-programme.pdf
	cp -f $(DIST)/papers/ttheory-vol1.pdf                            $(DIST)/nlm-max/03-ttheory-vol1-cosmos-matter.pdf
	cp -f $(DIST)/papers/ttheory-vol2.pdf                            $(DIST)/nlm-max/04-ttheory-vol2-mind-body.pdf
	cp -f $(DIST)/papers/ttheory-vol3.pdf                            $(DIST)/nlm-max/06-ttheory-vol3-culture-society.pdf
	cp -f $(DIST)/papers/ttheory-cheatsheet.pdf                      $(DIST)/nlm-max/cheatsheet.pdf
	cp -f $(DIST)/PROMPTS.md                                         $(DIST)/nlm-max/PROMPTS.md

nlm: nlm-papers nlm-ttheory

lulu: registry-fractal
	cp -f $(PAPERS_BLD)/omnibus-a4.pdf                               $(DIST)/lulu/01-omnibus-v2.pdf
	cp -f $(BOOKS_BLD)/ttheory-vol1.pdf                              $(DIST)/lulu/03-ttheory-vol1-cosmos-matter.pdf
	cp -f $(BOOKS_BLD)/ttheory-vol2.pdf                              $(DIST)/lulu/04-ttheory-vol2-mind-body.pdf
	cp -f $(BOOKS_BLD)/ttheory-vol3.pdf                              $(DIST)/lulu/05-ttheory-vol3-culture-society.pdf
	cp -f $(BOOKS_BLD)/book-gateway.pdf                              $(DIST)/lulu/ttheory-book-gateway.pdf
	cp -f $(BOOKS_BLD)/book-physics.pdf                              $(DIST)/lulu/ttheory-book-physics.pdf
	cp -f $(BOOKS_BLD)/book-neuroscience.pdf                         $(DIST)/lulu/ttheory-book-neuroscience.pdf
	cp -f $(BOOKS_BLD)/book-clinical-psychology.pdf                  $(DIST)/lulu/ttheory-book-clinical-psychology.pdf
	cp -f $(BOOKS_BLD)/book-computer-science.pdf                     $(DIST)/lulu/ttheory-book-computer-science.pdf
	cp -f $(BOOKS_BLD)/book-formal-mathematics.pdf                   $(DIST)/lulu/ttheory-book-formal-mathematics.pdf
	cp -f $(BOOKS_BLD)/book-consciousness.pdf                        $(DIST)/lulu/ttheory-book-consciousness.pdf
	cp -f $(BOOKS_BLD)/book-complex-systems.pdf                      $(DIST)/lulu/ttheory-book-complex-systems.pdf
	cp -f $(BOOKS_BLD)/book-music-arts.pdf                           $(DIST)/lulu/ttheory-book-music-arts.pdf
	cp -f $(BOOKS_BLD)/book-geophysics.pdf                           $(DIST)/lulu/ttheory-book-geophysics.pdf
	cp -f $(BOOKS_BLD)/book-social-science.pdf                       $(DIST)/lulu/ttheory-book-social-science.pdf
	cp -f $(BOOKS_BLD)/book-economics.pdf                            $(DIST)/lulu/ttheory-book-economics.pdf
	cp -f $(BOOKS_BLD)/book-law.pdf                                  $(DIST)/lulu/ttheory-book-law.pdf
	cp -f $(BOOKS_BLD)/book-ppe.pdf                                  $(DIST)/lulu/ttheory-book-ppe.pdf
	cp -f $(BOOKS_BLD)/book-psychiatry-asd.pdf                       $(DIST)/lulu/ttheory-book-psychiatry-asd.pdf

stuff: registry-fractal
	cp -f $(BOOKS_BLD)/booklet-gateway.pdf                           $(DIST)/stuff/ttheory-cheatsheet.pdf
	$(MAKE) -C lib/images/sticker
	cp -f lib/images/sticker/tt-sticker-t-theory-org.png               $(DIST)/stuff/t-theory-sticker.png
	cp -f lib/images/sticker/tt-label-symbol.png                       $(DIST)/stuff/t-theory-label-symbol.png
	cp -f lib/images/sticker/tt-label-wordmark.png                     $(DIST)/stuff/t-theory-label-wordmark.png
	cp -f lib/images/sticker/tt-label-strip.png                        $(DIST)/stuff/t-theory-label-strip.png

dist: dist-papers ttheory zenodo nlm lulu stuff nlm-uat
	$(MAKE) manifest

# Dist/MANIFEST.yaml: every released file, its sha256, its release and commit (ISS-140)
manifest:
	python paper/scripts/dist_manifest.py

nlm-uat: dist-papers ttheory
	cp -f $(DIST)/papers/omnibus-a4.pdf                              $(DIST)/nlm-uat/C1v2-omnibus-v2-AFTER.pdf
	cp -f $(DIST)/papers/ttheory-omnibus.pdf                         $(DIST)/nlm-uat/C2-fractal-thesis-AFTER.pdf
