/-
Copyright (c) 2026 Alistair Johnson. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE-APACHE.
Authors: Alistair Johnson
-/
import ChatClaims

/-!
# The chats' coverage, computed (ISS-126)

Every chat's threads as claims of the model, generated (privately) by `python sherlock/chats.py claims`:
a thread's route is a statement Lean decides against the issues model (ISSUES.md as Lean) or, for a
commit, a tag or a path, against what git said when the claims were generated. In `#status`'s words:
kernel-verified is covered (implemented and its ref holds, queued to a live issue, parked or discarded with
its reason); open is untriaged; refuted is a route that does not hold (a ref that does not exist, a thread
queued to an issue no longer live: route it again).

    python sherlock/chats.py issues && python sherlock/chats.py claims
    lake build ChatClaims
    lake env lean sherlock/ChatCoverage.lean
-/

-- 360 chats' lists appended: deeper than the default to walk.
set_option maxRecDepth 20000 in
#status ChatClaims.all