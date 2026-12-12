// desktop_probe — the desktop.watch spike oracle: a floating overlay that
// paints the LIVE desktop beneath it through draw.desktop, then frosts that
// honest scene with the existing capture/frost pipeline. Visual oracle:
// text inside the lens is bent/frosted, text outside stays sharp.
//
//   koruc desktop_probe.k -o /tmp/desktop_probe && /tmp/desktop_probe

import libs/host
import libs/canvas
import std/io

libs/canvas:remote.watch
libs/canvas:window.overlay(width: 480, height: 280, radius: 24.0)
| win mux |> libs/canvas:window.clear.color(win: mux, r: 0.0, g: 0.0, b: 0.0)
    |> libs/canvas:window.show(win: mux)
    |> libs/canvas:desktop.watch
    |> std/io:print.ln("desktop-probe: visible")
    |> libs/canvas:frames(win: mux, count: 600)
    ! frame f
        |> libs/canvas:draw.desktop(f, x: 0.0, y: 0.0, w: 480.0, h: 280.0)
        |> libs/canvas:draw.capture(f)
        |> libs/canvas:draw.frost(f, x: 0.0, y: 0.0, w: 480.0, h: 280.0, radius: 24.0, rough: 10.0, edge: 8.0, grain: 0.10, milk: 0.15, r: 0.06, g: 0.05, b: 0.10, a: 0.55)
    | done w2 |> libs/canvas:window.close(win: w2)
        |> std/io:print.ln("desktop-probe: done")
| err e |> std/io:print.ln("desktop-probe init failed: {{ e:s }}")
