---
type: belief
id: frag-permission-identity-is-interaction-surface-not-packaging
provenance: session
ts: 2026-12-12
---

A host verb that touches TCC is app-shaped from the first spike. macOS
keys privacy grants on the binary's designated requirement — the stable
signed bundle identity IS the iteration surface, not deployment plumbing
you add at the end.

Earned three times over: KOICE's mic/AX grants (signature-sensitive —
ad-hoc or changing signatures lose them), the screenlens probe (a stale
denial in the system TCC database suppressed the prompt entirely until
the app moved out of /tmp into ~/Applications, was re-signed with the
stable identity, lsregistered, and tccutil-reset), and desktop.watch
itself — verification only became possible when the probe binary was
packaged into a bundle whose identifier + certificate matched the
existing grant, which ANY binary satisfying the requirement inherits.

Consequences, in order of load-bearingness:

1. First grant requires a FULL process relaunch — preflight caches false
   for the process lifetime. Design probes to exit and restart, never
   to retry in-process.
2. A self-signed stable certificate preserves grants across rebuilds;
   ad-hoc does not. The signing identity is part of the spike, not the
   release.
3. ScreenCaptureKit exclusion must be APPLICATION-scoped — window-scoped
   exclusion races the overlay's own creation (the capture swallowed the
   lens itself; the feedback loop decayed to black at its fixed point).
   And because the shareable-content application list is read at watch
   time, watch must run AFTER the window exists. The summon lifecycle —
   show → watch, hide → unwatch — is not convenience, it is the correct
   ordering.
4. `tccutil reset` + relaunch is the recovery move when the prompt never
   appears; the System Settings row is cosmetic, `CGPreflight` is the
   truth.
