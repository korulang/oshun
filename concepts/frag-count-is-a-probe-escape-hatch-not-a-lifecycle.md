---
type: belief
id: frag-count-is-a-probe-escape-hatch-not-a-lifecycle
provenance: session
ts: 2026-11-25
---

A pump `count` is a probe escape hatch, never an application lifetime.
`frames` and `host.run` are blocking event pumps; automated probes need
a deterministic way to run a few iterations and return. That is the
whole legitimacy of the parameter. A persistent agent copies the probe
shape at its peril: `9999999` looks like "forever" but is a hidden
wall-clock expiry — at `host.run`'s nominal 4 ms tick it is about 11.1
hours, while a frame count is not even a stable time unit because frame
cadence varies.

The boundary is mechanism versus policy. The host surface may expose a
finite count because tests need one. The application chooses lifecycle:
quit, close, hide, process death. Omitting `count` must mean genuinely
unbounded operation, not a secretly substituted `INT32_MAX`. The
approximation is numerically large but semantically dishonest — a
persistent surface still auto-exits, just later, and overflow/capacity
arithmetic becomes part of the app's contract without saying so.

Design rule: persistent programs pass no count. Probes pass the smallest
count that exercises their oracle. `null` is not "very large"; it is no
cap. If a pump cannot express that honestly, the pump is the bug.
