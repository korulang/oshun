// narrative — ACP-session cards on the spring field. Prototype spike:
// the agent's own stream rendered as custody-free cards (derived, never
// authored — no editorial layer). Event kinds drive header color/label;
// the body line is the card's narrative content.
//
// Input: remote buttons (Siri Remote HID) + mouse/keyboard fallback.
//   dpad right/left (69/68) = cycle focus      center (128) = zoom to card
//   back (134) = release focus                 play (205) = drift toggle
//   mic hold (4) = listening indicator         power (48) = quit
//   → (124) / esc (53) same as remote nav/quit for scripted runs
//
//   koruc run canvas/tests/narrative.k live   — hold the window, play with it
//   koruc run canvas/tests/narrative.k        — scripted snaps to /tmp/narrative_*

import libs/host
import libs/canvas
import std/args
import std/store
import std/grid
import std/io

std/store:new(world) {
    frame: 0[i64], live: 0[i64], focus: -1[i64], hitid: -1[i64], drift: 1[i64],
    down: 0[i64], moved: 0[i64], face: 0[i64], listening: 0[i64]
}

std/store:new(fworld) {
    mx: 480.0[f64], my: 310.0[f64],
    dmx: 0.0[f64], dmy: 0.0[f64], dux: 0.0[f64], duy: 0.0[f64],
    alpha: 1.0[f64], ox: 0.0[f64], oy: 0.0[f64],
    cx: 0.0[f64], cy: 0.0[f64], ctx: 0.0[f64], cty: 0.0[f64],
    ux: 0.0[f64], uy: 0.0[f64],
    cz: 0.95[f64], ctz: 0.95[f64],
    parx: 0.0[f64], pary: 0.0[f64]
}

// kind: 0=user 1=agent 2=thought 3=tool 4=result 5=system — header + tint.
std/grid:new(node, size: 12) {
    x: 0.0[f64], y: 0.0[f64], vx: 0.0[f64], vy: 0.0[f64],
    zx: 0.0[f64], zy: 0.0[f64], rx: 0.0[f64], ry: 0.0[f64],
    t: 0.0[f64], touched: 0.0[f64], kind: 0.0[f64], line: 0.0[f64], s: 1.0[f64],
    kr: 0.0[f64], kg: 0.0[f64], kb: 0.0[f64],
    hx: 0.0[f64], hy: 0.0[f64], hw: 0.0[f64], hh: 0.0[f64]
}

// A loose 4×3 lattice (10 used), jittered starts, staggered touched so the
// drift ages differ — same shape as field_cam.
for(0..12)
! each i |> std/grid:stored {
    node[i].zx: 200.0 + @as(f64, @floatFromInt(i - (i / 4) * 4)) * 190.0,
    node[i].zy: 140.0 + @as(f64, @floatFromInt(i / 4)) * 200.0,
    node[i].x: 200.0 + @as(f64, @floatFromInt(i - (i / 4) * 4)) * 190.0 + @as(f64, @floatFromInt((i * 137) % 67)) - 33.0,
    node[i].y: 140.0 + @as(f64, @floatFromInt(i / 4)) * 200.0 + @as(f64, @floatFromInt((i * 89) % 53)) - 26.0,
    node[i].rx: 200.0 + @as(f64, @floatFromInt(i - (i / 4) * 4)) * 190.0 + @as(f64, @floatFromInt((i * 137) % 67)) - 33.0,
    node[i].ry: 140.0 + @as(f64, @floatFromInt(i / 4)) * 200.0 + @as(f64, @floatFromInt((i * 89) % 53)) - 26.0,
    node[i].touched: @as(f64, @floatFromInt(0 - @as(i64, @intCast(i)) * 25)),
    node[i].kr: if (node[i].line == 0.0) 0.20 else if (node[i].line == 1.0) 0.16 else if (node[i].line == 2.0) 0.55 else if (node[i].line == 3.0) 0.90 else if (node[i].line == 4.0) 0.45 else if (node[i].line == 5.0) 0.16 else if (node[i].line == 6.0) 0.90 else if (node[i].line == 7.0) 0.45 else if (node[i].line == 8.0) 0.16 else if (node[i].line == 9.0) 0.16 else if (node[i].line == 10.0) 0.55 else 0.60,
    node[i].kg: if (node[i].line == 0.0) 0.45 else if (node[i].line == 1.0) 0.45 else if (node[i].line == 2.0) 0.50 else if (node[i].line == 3.0) 0.86 else if (node[i].line == 4.0) 0.50 else if (node[i].line == 5.0) 0.45 else if (node[i].line == 6.0) 0.86 else if (node[i].line == 7.0) 0.50 else if (node[i].line == 8.0) 0.45 else if (node[i].line == 9.0) 0.45 else if (node[i].line == 10.0) 0.50 else 0.35,
    node[i].kb: if (node[i].line == 0.0) 0.95 else if (node[i].line == 1.0) 0.70 else if (node[i].line == 2.0) 0.58 else if (node[i].line == 3.0) 0.78 else if (node[i].line == 4.0) 0.92 else if (node[i].line == 5.0) 0.70 else if (node[i].line == 6.0) 0.78 else if (node[i].line == 7.0) 0.92 else if (node[i].line == 8.0) 0.70 else if (node[i].line == 9.0) 0.70 else if (node[i].line == 10.0) 0.58 else 1.00
}

// kind gets its own pass — if/else field values only parse in tail position.
for(0..12)
! each i |> std/grid:stored {
    node[i].kind: if (node[i].line == 0.0) 0.0 else if (node[i].line == 1.0) 1.0 else if (node[i].line == 2.0) 2.0 else if (node[i].line == 3.0) 3.0 else if (node[i].line == 4.0) 4.0 else if (node[i].line == 5.0) 1.0 else if (node[i].line == 6.0) 3.0 else if (node[i].line == 7.0) 4.0 else if (node[i].line == 8.0) 1.0 else if (node[i].line == 9.0) 1.0 else if (node[i].line == 10.0) 2.0 else 5.0,
    node[i].line: @as(f64, @floatFromInt(i))
}

// Sim passes — same shape as field_cam: zone attraction, pairwise
// charge+collide, integrate with drift clock and render-lerp.
tor zone-pull {}
zone-pull = std/grid:sweep(node)
! sweep n |> std/grid:stored { n.vx: n.vx + (n.zx - n.x) * 0.5 * fworld.alpha, n.vy: n.vy + (n.zy - n.y) * 0.5 * fworld.alpha }

tor pairwise {}
pairwise = for(0..12)
    ! each i |> for(0..12)
        ! each j |> std/grid:stored {
            node[i].vx: node[i].vx + (node[i].x - node[j].x) * if ((node[i].x - node[j].x) * (node[i].x - node[j].x) + (node[i].y - node[j].y) * (node[i].y - node[j].y) > 1.0) (24000.0 * fworld.alpha / ((node[i].x - node[j].x) * (node[i].x - node[j].x) + (node[i].y - node[j].y) * (node[i].y - node[j].y)) / @sqrt((node[i].x - node[j].x) * (node[i].x - node[j].x) + (node[i].y - node[j].y) * (node[i].y - node[j].y)) + if ((node[i].x - node[j].x) * (node[i].x - node[j].x) + (node[i].y - node[j].y) * (node[i].y - node[j].y) < 25600.0) (160.0 - @sqrt((node[i].x - node[j].x) * (node[i].x - node[j].x) + (node[i].y - node[j].y) * (node[i].y - node[j].y))) * 0.30 * fworld.alpha / @sqrt((node[i].x - node[j].x) * (node[i].x - node[j].x) + (node[i].y - node[j].y) * (node[i].y - node[j].y)) else 0.0) else 0.0,
            node[i].vy: node[i].vy + (node[i].y - node[j].y) * if ((node[i].x - node[j].x) * (node[i].x - node[j].x) + (node[i].y - node[j].y) * (node[i].y - node[j].y) > 1.0) (24000.0 * fworld.alpha / ((node[i].x - node[j].x) * (node[i].x - node[j].x) + (node[i].y - node[j].y) * (node[i].y - node[j].y)) / @sqrt((node[i].x - node[j].x) * (node[i].x - node[j].x) + (node[i].y - node[j].y) * (node[i].y - node[j].y)) + if ((node[i].x - node[j].x) * (node[i].x - node[j].x) + (node[i].y - node[j].y) * (node[i].y - node[j].y) < 25600.0) (160.0 - @sqrt((node[i].x - node[j].x) * (node[i].x - node[j].x) + (node[i].y - node[j].y) * (node[i].y - node[j].y))) * 0.30 * fworld.alpha / @sqrt((node[i].x - node[j].x) * (node[i].x - node[j].x) + (node[i].y - node[j].y) * (node[i].y - node[j].y)) else 0.0) else 0.0
        }

tor integrate {}
integrate = std/grid:sweep(node)
! sweep n |> std/grid:stored {
    n.vx: n.vx * 0.90, n.vy: n.vy * 0.90,
    n.x: @min(890.0, @max(70.0, n.x + n.vx)),
    n.y: @min(560.0, @max(60.0, n.y + n.vy)),
    n.t: if (world.drift == 0) 0.0 else @min(1.0, @max(0.0, (@as(f64, @floatFromInt(world.frame)) - n.touched) / 300.0)),
    n.rx: n.rx + (n.x - n.rx) * 0.14,
    n.ry: n.ry + (n.y - n.ry) * 0.14
}

tor cam-solve {}
cam-solve = std/grid:sweep(node)
! sweep n |> std/grid:stored {
    n.s: fworld.cz * (1.0 - 0.5 * n.t),
    n.hw: 190.0 * fworld.cz * (1.0 - 0.5 * n.t), n.hh: 120.0 * fworld.cz * (1.0 - 0.5 * n.t),
    n.hx: 480.0 + (n.rx - 480.0) * fworld.cz + fworld.ox - 95.0 * fworld.cz * (1.0 - 0.5 * n.t),
    n.hy: 310.0 + (n.ry - 310.0) * fworld.cz + fworld.oy - 60.0 * fworld.cz * (1.0 - 0.5 * n.t)
}

libs/canvas:window.open(width: 960, height: 620, title: "narrative — acp field, esc quits")
| win w |> libs/canvas:window.clear.color(win: w, r: 0.10, g: 0.10, b: 0.15)
    |> std/args:get(index: 1)
        | arg a |> std/store:stored { world.live: if (a == "live") 1 else 0 }
        | out-of-bounds |> std/store:stored { world.live: 1 }
    |> libs/canvas:font.load(win: w, path: "/System/Library/Fonts/SFNSMono.ttf")
        | font fnt |> std/store:stored { world.face: fnt }
        | err e |> std/io:print.ln("font failed: {{ e:s }}")
    |> libs/canvas:frames(win: w, count: if (world.live == 1) 999999 else 380)
        ! frame f
            |> std/store:stored { world.frame: world.frame + 1 }
            |> std/store:stored { fworld.alpha: @max(0.03, fworld.alpha * 0.995) }
            |> std/store:stored { fworld.cx: fworld.cx + (fworld.ctx - fworld.cx) * 0.12, fworld.cy: fworld.cy + (fworld.cty - fworld.cy) * 0.12, fworld.cz: fworld.cz + (fworld.ctz - fworld.cz) * 0.10 }
            |> std/store:stored { fworld.parx: fworld.parx + (((fworld.mx - 480.0) / 480.0) * 12.0 - fworld.parx) * 0.08, fworld.pary: fworld.pary + (((fworld.my - 310.0) / 310.0) * 12.0 - fworld.pary) * 0.08 }
            |> std/store:stored { fworld.ox: fworld.cx + fworld.ux + fworld.parx, fworld.oy: fworld.cy + fworld.uy + fworld.pary }
            |> if (world.focus >= 0)
                | then |> std/store:stored { fworld.ctx: (480.0 - node[world.focus].rx) * fworld.ctz, fworld.cty: (310.0 - node[world.focus].ry) * fworld.ctz }
            |> zone-pull() |> pairwise() |> integrate() |> cam-solve()
            // Dark field — the narrative room, not champagne.
            |> libs/canvas:draw.roundrect(f, x: 0.0, y: 0.0, w: 960.0, h: 620.0, radius: 0.0, r: 0.07, g: 0.07, b: 0.11, a: 1.0)
            |> if (world.face >= 0)
                | then |> libs/canvas:draw.text(f, x: 18.0, y: 16.0, size: 20.0, r: 0.85, g: 0.80, b: 0.70, a: 0.6, text: "narrative")
            |> if (world.face >= 0 and world.listening == 1)
                | then |> libs/canvas:draw.text(f, x: 880.0, y: 16.0, size: 13.0, r: 1.0, g: 0.55, b: 0.30, a: 0.9, text: "listening")
            // Zone dots then cards, LOD'd by apparent scale.
            |> for(0..12)
                ! each i |> libs/canvas:draw.rect(f, x: 480.0 + (node[i].zx - 480.0) * fworld.cz + fworld.ox - 2.0, y: 310.0 + (node[i].zy - 310.0) * fworld.cz + fworld.oy - 2.0, w: 4.0, h: 4.0, r: 0.4, g: 0.35, b: 0.3, a: 0.3)
            |> for(0..12)
                ! each i |> if (node[i].s >= 0.75)
                    | then |> libs/canvas:draw.shadow(f, x: node[i].hx + 2.0, y: node[i].hy + 5.0, w: node[i].hw, h: node[i].hh, radius: 10.0 * node[i].s, blur: 14.0 * node[i].s, r: 0.0, g: 0.0, b: 0.0, a: 0.4 * (1.0 - 0.6 * node[i].t))
                        |> libs/canvas:draw.panel(f, x: node[i].hx, y: node[i].hy, w: node[i].hw, h: node[i].hh, radius: 10.0 * node[i].s, r: 0.13, g: 0.13, b: 0.19, a: 1.0 - 0.5 * node[i].t, bw: 1.5, br: node[i].kr, bg: node[i].kg, bb: node[i].kb, ba: 0.9 * (1.0 - 0.5 * node[i].t))
                        // kind header — the event type, colored.
                        |> libs/canvas:draw.rect(f, x: node[i].hx, y: node[i].hy, w: node[i].hw, h: 18.0 * node[i].s, r: node[i].kr, g: node[i].kg, b: node[i].kb, a: 0.85 * (1.0 - 0.5 * node[i].t))
                        // body — the narrative line, per-card dispatch.
                        |> if (world.face >= 0)
                            | then |> if (node[i].line == 0.0)
                                | then |> libs/canvas:draw.text(f, x: node[i].hx + 12.0 * node[i].s, y: node[i].hy + 30.0 * node[i].s, size: 10.5 * node[i].s, r: 0.88, g: 0.85, b: 0.78, a: 0.95 * (1.0 - 0.5 * node[i].t), text: "refactor the auth middleware - the refresh path feels racy")
                                | else |> if (node[i].line == 1.0)
                                    | then |> libs/canvas:draw.text(f, x: node[i].hx + 12.0 * node[i].s, y: node[i].hy + 30.0 * node[i].s, size: 10.5 * node[i].s, r: 0.75, g: 0.82, b: 0.95, a: 0.95 * (1.0 - 0.5 * node[i].t), text: "I'll start by reading the current implementation before touching anything")
                                    | else |> if (node[i].line == 2.0)
                                        | then |> libs/canvas:draw.text(f, x: node[i].hx + 12.0 * node[i].s, y: node[i].hy + 30.0 * node[i].s, size: 10.5 * node[i].s, r: 0.65, g: 0.60, b: 0.70, a: 0.9 * (1.0 - 0.5 * node[i].t), text: "the token refresh and the session check look like they can interleave")
                                        | else |> if (node[i].line == 3.0)
                                            | then |> libs/canvas:draw.text(f, x: node[i].hx + 12.0 * node[i].s, y: node[i].hy + 30.0 * node[i].s, size: 10.5 * node[i].s, r: 0.85, g: 0.80, b: 0.60, a: 0.95 * (1.0 - 0.5 * node[i].t), text: "read_file(src/lib/auth/refresh.ts)")
                                            | else |> if (node[i].line == 4.0)
                                                | then |> libs/canvas:draw.text(f, x: node[i].hx + 12.0 * node[i].s, y: node[i].hy + 30.0 * node[i].s, size: 10.5 * node[i].s, r: 0.70, g: 0.75, b: 0.70, a: 0.9 * (1.0 - 0.5 * node[i].t), text: "84 lines - the await between validate and rotate is the gap")
                                                | else |> if (node[i].line == 5.0)
                                                    | then |> libs/canvas:draw.text(f, x: node[i].hx + 12.0 * node[i].s, y: node[i].hy + 30.0 * node[i].s, size: 10.5 * node[i].s, r: 0.75, g: 0.82, b: 0.95, a: 0.95 * (1.0 - 0.5 * node[i].t), text: "found it - the race is between refresh_token and the expiry check")
                                                    | else |> if (node[i].line == 6.0)
                                                        | then |> libs/canvas:draw.text(f, x: node[i].hx + 12.0 * node[i].s, y: node[i].hy + 30.0 * node[i].s, size: 10.5 * node[i].s, r: 0.85, g: 0.80, b: 0.60, a: 0.95 * (1.0 - 0.5 * node[i].t), text: "edit_file(refresh.ts, +14 -6)")
                                                        | else |> if (node[i].line == 7.0)
                                                            | then |> libs/canvas:draw.text(f, x: node[i].hx + 12.0 * node[i].s, y: node[i].hy + 30.0 * node[i].s, size: 10.5 * node[i].s, r: 0.70, g: 0.75, b: 0.70, a: 0.9 * (1.0 - 0.5 * node[i].t), text: "applied - mutex now wraps validate-rotate as one critical section")
                                                            | else |> if (node[i].line == 8.0)
                                                                | then |> libs/canvas:draw.text(f, x: node[i].hx + 12.0 * node[i].s, y: node[i].hy + 30.0 * node[i].s, size: 10.5 * node[i].s, r: 0.75, g: 0.82, b: 0.95, a: 0.95 * (1.0 - 0.5 * node[i].t), text: "auth tests pass - 14/14. Want me to run the full suite before committing?")
                                                                | else |> libs/canvas:draw.text(f, x: node[i].hx + 12.0 * node[i].s, y: node[i].hy + 30.0 * node[i].s, size: 10.5 * node[i].s, r: 0.80, g: 0.75, b: 0.95, a: 0.9 * (1.0 - 0.5 * node[i].t), text: "checkpoint - session journal synced, 10 events durable")
                    | else |> if (node[i].s >= 0.38)
                        | then |> libs/canvas:draw.panel(f, x: node[i].hx, y: node[i].hy, w: node[i].hw, h: node[i].hh, radius: 10.0 * node[i].s, r: 0.12, g: 0.12, b: 0.18, a: 0.9 * (1.0 - 0.5 * node[i].t), bw: 1.0, br: node[i].kr, bg: node[i].kg, bb: node[i].kb, ba: 0.6 * (1.0 - 0.5 * node[i].t))
                            |> libs/canvas:draw.rect(f, x: node[i].hx, y: node[i].hy, w: node[i].hw, h: 14.0 * node[i].s, r: node[i].kr, g: node[i].kg, b: node[i].kb, a: 0.7 * (1.0 - 0.5 * node[i].t))
                        | else |> libs/canvas:draw.roundrect(f, x: node[i].hx, y: node[i].hy, w: node[i].hw, h: node[i].hh, radius: 8.0 * node[i].s, r: 0.10, g: 0.10, b: 0.16, a: 0.8 * (1.0 - 0.5 * node[i].t))
                            |> libs/canvas:draw.rect(f, x: node[i].hx, y: node[i].hy, w: node[i].hw, h: 12.0 * node[i].s, r: node[i].kr, g: node[i].kg, b: node[i].kb, a: 0.7 * (1.0 - 0.5 * node[i].t))
            // Focus ring.
            |> if (world.focus >= 0)
                | then |> libs/canvas:draw.panel(f, x: node[world.focus].hx - 5.0, y: node[world.focus].hy - 5.0, w: node[world.focus].hw + 10.0, h: node[world.focus].hh + 10.0, radius: 12.0, r: 0.6, g: 0.7, b: 1.0, a: 0.0, bw: 2.0, br: 0.6, bg: 0.7, bb: 1.0, ba: 0.85)
            // Scripted receipts (non-live only).
            |> if (world.frame == 40 and world.live == 0)
                | then |> libs/canvas:window.snap(path: "/tmp/narrative_1_field.bmp")
            |> if (world.frame == 90 and world.live == 0)
                | then |> libs/canvas:window.snap(path: "/tmp/narrative_2_settled.bmp")
            |> if (world.frame == 100 and world.live == 0)
                | then |> libs/canvas:input.key(code: 124)
            |> if (world.frame == 130 and world.live == 0)
                | then |> libs/canvas:window.snap(path: "/tmp/narrative_3_focus.bmp")
            |> if (world.frame == 140 and world.live == 0)
                | then |> libs/canvas:input.key(code: 124)
            |> if (world.frame == 170 and world.live == 0)
                | then |> libs/canvas:window.snap(path: "/tmp/narrative_4_focus2.bmp")
            |> if (world.frame == 180 and world.live == 0)
                | then |> libs/canvas:input.key(code: 15)
            |> if (world.frame == 210 and world.live == 0)
                | then |> libs/canvas:window.snap(path: "/tmp/narrative_5_reset.bmp")
            |> if (world.frame == 330 and world.live == 0)
                | then |> libs/canvas:window.snap(path: "/tmp/narrative_6_drift.bmp")
            |> if (world.frame == 350 and world.live == 0)
                | then |> libs/host:quit()
        ! mouse-move e
            |> std/store:stored { fworld.mx: e.x, fworld.my: e.y }
        ! mouse-down e
            |> std/store:stored { world.down: 1, world.moved: 0 }
            |> std/store:stored { fworld.dmx: e.x, fworld.dmy: e.y, fworld.dux: fworld.ux, fworld.duy: fworld.uy }
        ! mouse-drag e
            |> if (world.down == 1)
                | then |> std/store:stored { world.moved: if ((e.x - fworld.dmx) * (e.x - fworld.dmx) + (e.y - fworld.dmy) * (e.y - fworld.dmy) > 25.0) 1 else world.moved }
                    |> if (world.moved == 1)
                        | then |> std/store:stored { fworld.ux: fworld.dux + (e.x - fworld.dmx), fworld.uy: fworld.duy + (e.y - fworld.dmy) }
        ! mouse-up e
            |> std/store:stored { world.down: 0 }
            |> if (world.moved == 0)
                | then |> std/store:stored { world.hitid: -1 }
                    |> for(0..12)
                        ! each i |> if (e.x >= node[i].hx and e.x < node[i].hx + node[i].hw and e.y >= node[i].hy and e.y < node[i].hy + node[i].hh)
                            | then |> std/grid:stored { node[i].touched: @as(f64, @floatFromInt(world.frame)) }
                                |> std/store:stored { world.hitid: @as(i64, @intCast(i)) }
                    |> if (world.hitid >= 0)
                        | then |> std/store:stored { world.focus: world.hitid } |> std/store:stored { fworld.ctz: 1.35 }
                        | else |> std/store:stored { world.focus: -1 } |> std/store:stored { fworld.ctx: 0.0, fworld.cty: 0.0 }
        ! scroll e
            |> std/store:stored { fworld.ctz: @min(4.0, @max(0.30, fworld.ctz * (if (e.dy > 0.0) 1.0 - 0.20 * @sqrt(@sqrt(fworld.ctz)) else 1.0 + 0.20 * @sqrt(@sqrt(fworld.ctz))))) }
        ! key-down k when k.code == 124
            |> std/store:stored { world.focus: if (world.focus + 1 >= 12) 0 else world.focus + 1 }
            |> std/store:stored { fworld.ctz: 1.35 }
            |> std/grid:stored { node[world.focus].touched: @as(f64, @floatFromInt(world.frame)) }
        ! key-down k when k.code == 123
            |> std/store:stored { world.focus: if (world.focus - 1 < 0) 11 else world.focus - 1 }
            |> std/store:stored { fworld.ctz: 1.35 }
            |> std/grid:stored { node[world.focus].touched: @as(f64, @floatFromInt(world.frame)) }
        ! key-down k when k.code == 36
            |> std/store:stored { world.focus: -1 }
            |> std/store:stored { fworld.ctx: 0.0, fworld.cty: 0.0, fworld.ux: 0.0, fworld.uy: 0.0, fworld.ctz: 0.95 }
        ! key-down k when k.code == 2
            |> std/store:stored { world.drift: if (world.drift == 0) 1 else 0 }
        ! remote-button r when r.down == 1 and r.page == 12 and r.button == 69   // dpad right — next card
            |> std/store:stored { world.focus: if (world.focus + 1 >= 12) 0 else world.focus + 1 }
            |> std/store:stored { fworld.ctz: 1.35 }
            |> std/grid:stored { node[world.focus].touched: @as(f64, @floatFromInt(world.frame)) }
        ! remote-button r when r.down == 1 and r.page == 12 and r.button == 68   // dpad left — previous card
            |> std/store:stored { world.focus: if (world.focus - 1 < 0) 11 else world.focus - 1 }
            |> std/store:stored { fworld.ctz: 1.35 }
            |> std/grid:stored { node[world.focus].touched: @as(f64, @floatFromInt(world.frame)) }
        ! remote-button r when r.down == 1 and r.page == 12 and r.button == 128  // center — zoom to focused card
            |> if (world.focus >= 0)
                | then |> std/store:stored { fworld.ctz: 1.6 }
        ! remote-button r when r.down == 1 and r.page == 1 and r.button == 134   // back — release focus
            |> std/store:stored { world.focus: -1 }
            |> std/store:stored { fworld.ctx: 0.0, fworld.cty: 0.0, fworld.ux: 0.0, fworld.uy: 0.0, fworld.ctz: 0.95 }
        ! remote-button r when r.down == 1 and r.page == 12 and r.button == 205  // play — drift toggle
            |> std/store:stored { world.drift: if (world.drift == 0) 1 else 0 }
        ! remote-button r when r.down == 1 and r.page == 12 and r.button == 4    // mic — hold to talk
            |> std/store:stored { world.listening: 1 }
        ! remote-button r when r.down == 0 and r.page == 12 and r.button == 4    // mic release
            |> std/store:stored { world.listening: 0 }
        ! remote-button r when r.down == 1 and r.page == 12 and r.button == 48   // power — quit
            |> libs/host:quit()
        ! key-down k when k.code == 53 |> libs/host:quit()
        ! close |> libs/host:quit()
        | done w2 |> libs/canvas:window.close(win: w2) |> std/io:print.ln("narrative: closed")
| err e |> std/io:print.ln("metal init failed: {{ e:s }}")
