---
type: belief
id: frag-ax-messaging-needs-a-windowserver-connection
provenance: session
ts: 2026-11-27
---

Accessibility trust is necessary but not sufficient for direct AX
messaging. A bare command-line process can report
`AXIsProcessTrusted() == true` while every
`AXUIElementCopyAttributeValue` on the systemwide element fails
`kAXErrorCannotComplete` (-25204). The missing piece is the process's
WindowServer/AppKit connection.

Creating `NSApplication.sharedApplication` — in Oshun terms, calling
the host's `ensureApp()` — is enough to make the same probe succeed:
`AXFocusedApplication` copies an `AXApplication`, and
`AXFocusedUIElement` copies the focused element. The observable
difference was direct and reproducible in a Swift control.

Design rule: any low-level AX entry point must establish the host app
connection before messaging the accessibility server. Do not infer
permission health from `AXIsProcessTrusted` alone; trust answers the
TCC question, not the WindowServer-connection question. AX probes that
forget this fail generically and look like absent focus, absent
attributes, or broken permissions when they are really an uninitialized
host process.
