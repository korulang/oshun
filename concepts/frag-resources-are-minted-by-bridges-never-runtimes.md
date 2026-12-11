---
type: belief
id: frag-resources-are-minted-by-bridges-never-runtimes
provenance: session
ts: 2026-12-11
---

A runtime cannot mint resources. Lua cannot open a file it understands
as a custodied object; a guest language's only path to the world has
always been FFI or host bindings, and what comes back is a bare handle
whose lifetime is garbage collection plus hope. The industry answer —
more bindings, per language, per host, forever — is where type safety
goes to die.

The inversion this project is built on: resource minting was never the
runtime's job. It is the bridge's job. A runtime — Koru, Aburo, Lua,
whatever comes next — does not receive capabilities; it receives a
bridge attachment with a vocabulary profile. Every resource lives
behind an opaque bridge reference carrying contract state, custody
obligations, transition history, and provenance. There is exactly one
place in the system where custody is real, and every language relates
to it the same way.

The consequences, each load-bearing:

**The transport-invariant membrane.** The unit of communication is the
ordinal invocation envelope: fixed rows of plain integers and opaque
numeric references, outcome and delivery evidence back. No pointers,
no object graphs, no serialization step. Because the wire format is
fixed-width pointer-free rows, the wire format and the shared-memory
format are the same format. The cost ladder — direct in-process
dispatch, in-process ring hop, shared-memory ring across processes,
unix socket, network — changes only latency, never semantics. A
program composing bridge capabilities is byte-identical at every
rung. Isolation becomes an operator decision per attachment, not a
rewrite.

**The anti-remoting law.** This is not .NET Remoting, and the
difference must be enforced, not remembered: invocations cross,
resources never do. No transparent remote objects; the home bridge
owns custody always; transport failure, capability refusal, and
custody failure are distinct outcome classes; no hidden object-graph
serialization; evidence survives every boundary uncollapsed. A proxy
is a membrane endpoint, never a local object wearing a remote
costume.

**Sandboxing becomes real.** A guest runtime with no FFI whose only
capability path is a profiled bridge attachment is caged by
construction — the channel through which it could act is enumerated,
enforced, and narrow. Partial sharing is attenuation: the human UI
attachment, the agent attachment, and the Lua attachment see different
vocabularies over one shared world. Complete isolation is simply two
bridges sharing nothing; federation, when it comes, is explicit
export of a scoped lease, never a passed pointer.

Open questions, honestly named — these are probes, not confidence:

- **Participant death.** A Vyukov ring tolerates contention but not a
  producer dying between the slot CAS and the sequence publish.
  Cross-process, death semantics are the central design problem;
  re-attach from bridge state is the hypothesis, transparent healing
  is the trap.
- **Wakeup cost.** macOS has no futex or eventfd; spin-then-wait on a
  mach primitive is unmeasured. "Way above audio rate" is a hypothesis
  until a shm-ring ping-pong probe measures roundtrips and tail
  latency.
- **Bulk payloads.** Fixed rows fit in slots; large payloads should
  live in bridge-owned memory behind opaque refs so the ring never
  carries bulk data at all. Unverified as a discipline.
- **The keystone number.** The vision lives or dies on the cost of
  the local call. If same-process ordinal dispatch costs microseconds
  instead of nanoseconds, programs will route around the bridge for
  hot paths and the membrane erodes. First measurement landed same
  day: single-threaded enqueue+dequeue roundtrip on one named u64
  ring, uncontended, Debug build — 999,999 iterations in 45.19ms,
  ~45ns per roundtrip, ~22 million roundtrips per second
  (/tmp/ringprobe/probe.k, 2026-12-11). Against a 5ms audio period
  that is roughly 100,000 roundtrips per period — four orders of
  magnitude above audio rate before any ReleaseFast or shared-memory
  work. The in-process rung is validated; the cross-process shm rung
  remains the unmeasured one.

Falsification ladder, cheapest first: (a) in-process ring roundtrip
cost — MEASURED, ~45ns/pair, hypothesis survives; (b) shm-ring
cross-process ping-pong rate;
(c) kill -9 a producer mid-stream and observe; (d) co-located Lua
and Koru attachments interleaving mutations on one bridge resource
with custody evidence in the record.

Originated 2026-12-11 in the Omni overlay-stratum conversation, where
the HCI server turned out to be the first world important enough to
deserve one bridge with many attachments. Rulings were explicitly
parked during brainstorming; this fragment records the belief, not a
commitment.
