// aurora — the "UI Moments" dark-aurora video reproduction, as a thin
// COMPOSITION over the reusable canvas/aurora package. The frame is the
// sandwich: step the comet engine -> frame-behind -> content -> comet-draw
// — everything between behind and comet is replaceable content. Package
// tors are pure (corpus contract: consumer owns the stores); the engine
// state lives here. This file's content is the video's landing page: nav
// bar, hero text, iridescent prompt box, four glass feature cards.
//
//   koruc run canvas/tests/aurora.k                  (live — esc quits)
//   koruc canvas/tests/aurora.k -o /tmp/aurora_bin && /tmp/aurora_bin snap

import libs/host
import libs/canvas
import libs/math
import std/args
import std/store
import std/io
import aurora/comet
import aurora/frame
import aurora/prompt_box
import aurora/card

std/store:new(world) {
    frame: 0[i64],
    snap: 0[i64],
    bold: 0[i64],
    nav: 0[i64],
    seg: 0[i64],
}

std/store:new(clock) {
    ph: 0.0[f64],
    u: 0.0[f64],
    s: 0.0[f64],
    e: 0.0[f64],
    hx: 292.0[f64],
    sx: 332.0[f64],
    cx: 690.0[f64], cy: 325.0[f64],
    h1x: 690.0[f64], h1y: 325.0[f64],
    h2x: 690.0[f64], h2y: 325.0[f64],
    h3x: 690.0[f64], h3y: 325.0[f64],
    h4x: 690.0[f64], h4y: 325.0[f64],
    h5x: 690.0[f64], h5y: 325.0[f64],
    h6x: 690.0[f64], h6y: 325.0[f64],
    h7x: 690.0[f64], h7y: 325.0[f64],
    h8x: 690.0[f64], h8y: 325.0[f64],
    h9x: 690.0[f64], h9y: 325.0[f64],
    h10x: 690.0[f64], h10y: 325.0[f64],
    h11x: 690.0[f64], h11y: 325.0[f64],
    h12x: 690.0[f64], h12y: 325.0[f64],
    h13x: 690.0[f64], h13y: 325.0[f64],
    h14x: 690.0[f64], h14y: 325.0[f64],
    h15x: 690.0[f64], h15y: 325.0[f64],
    h16x: 690.0[f64], h16y: 325.0[f64],
    surge: 0.0[f64],
    pboost: 0.0[f64],
}

// The comet's orbit: 8 seamless quadratic Bezier segments as constant data.
std/store:new(segs, capacity: 8) {
    id: i64,
    x0: f64, y0: f64,
    mx: f64, my: f64,
    x1: f64, y1: f64,
}

// The four feature cards as content data — chromatic rim identity per card.
std/store:new(cards, capacity: 4) {
    id: i64,
    x: f64,
    lx0: f64, ly0: f64,
    r0: f64, g0: f64, b0: f64,
    lx1: f64, ly1: f64,
    r1: f64, g1: f64, b1: f64,
}

std/store:insert(segs) { id: 0, x0: 690.0, y0: 324.0, mx: 410.0, my: 334.0, x1: 214.0, y1: 364.0 }
| row _ |> std/store:insert(segs) { id: 1, x0: 214.0, y0: 364.0, mx: 830.0, my: 362.0, x1: 748.0, y1: 266.0 }
    | row _ |> std/store:insert(segs) { id: 2, x0: 748.0, y0: 266.0, mx: 610.0, my: 112.0, x1: 404.0, y1: 58.0 }
        | row _ |> std/store:insert(segs) { id: 3, x0: 404.0, y0: 58.0, mx: 528.0, my: 98.0, x1: 586.0, y1: 222.0 }
            | row _ |> std/store:insert(segs) { id: 4, x0: 586.0, y0: 222.0, mx: 716.0, my: 322.0, x1: 760.0, y1: 374.0 }
                | row _ |> std/store:insert(segs) { id: 5, x0: 760.0, y0: 374.0, mx: 938.0, my: 432.0, x1: 896.0, y1: 132.0 }
                    | row _ |> std/store:insert(segs) { id: 6, x0: 896.0, y0: 132.0, mx: 460.0, my: 26.0, x1: 84.0, y1: 134.0 }
                        | row _ |> std/store:insert(segs) { id: 7, x0: 84.0, y0: 134.0, mx: 206.0, my: 332.0, x1: 690.0, y1: 324.0 }
                            | row _ |> std/store:insert(cards) { id: 0, x: 136.0, lx0: 152.0, ly0: 376.0, r0: 0.34, g0: 0.76, b0: 1.0, lx1: 224.0, ly1: 365.0, r1: 0.78, g1: 0.44, b1: 0.98 }
                                | row _ |> std/store:insert(cards) { id: 1, x: 312.0, lx0: 382.0, ly0: 365.0, r0: 1.0, g0: 0.84, b0: 0.36, lx1: 458.0, ly1: 372.0, r1: 0.36, g1: 0.94, b1: 0.62 }
                                    | row _ |> std/store:insert(cards) { id: 2, x: 488.0, lx0: 548.0, ly0: 365.0, r0: 0.36, g0: 0.92, b0: 0.96, lx1: 626.0, ly1: 369.0, r1: 0.58, g1: 0.50, b1: 1.0 }
                                        | row _ |> std/store:insert(cards) { id: 3, x: 664.0, lx0: 718.0, ly0: 366.0, r0: 0.96, g0: 0.46, b0: 0.70, lx1: 808.0, ly1: 370.0, r1: 1.0, g1: 0.68, b1: 0.30 }

libs/canvas:window.open(width: 960, height: 540, title: "UI Moments — aurora")
| win w |> libs/canvas:window.clear.color(win: w, r: 0.018, g: 0.018, b: 0.022)
    |> std/args:get(index: 1)
        | arg a |> std/store:stored { world.snap: if (a == "snap") 1 else 0 }
        | out-of-bounds |> std/store:stored { world.snap: 0 }
    |> libs/canvas:font.load(win: w, path: "/System/Library/Fonts/Supplemental/Arial Bold.ttf")
        | font bf |> std/store:stored { world.bold: bf }
            |> libs/canvas:text.offset(win: w, text: "Imagine anything", size: 41.0, face: bf, index: 16) : hw
            |> libs/canvas:text.offset(win: w, text: "Write, design and compose with UI Moments.", size: 13.0, face: 0, index: 42) : sw
            |> std/store:stored { clock.hx: 480.0 - hw / 2.0, clock.sx: 480.0 - sw / 2.0 }
        | err fe |> std/io:print.ln("bold font failed: {{ fe:s }}")
    |> libs/canvas:frames(win: w, count: 99999)
        ! frame f
            // COMET ENGINE — consumer-owned state, package renders
            |> std/store:stored { world.frame: world.frame + 1 }
            |> std/store:stored { clock.ph: clock.ph + 0.016, clock.u: @as(f64, @floatFromInt(@mod(world.frame, 400))) / 400.0 }
            |> std/store:stored { world.seg: @intFromFloat(@floor(clock.u * 8.0)) }
            |> std/store:stored { clock.s: clock.u * 8.0 - @floor(clock.u * 8.0) }
            |> libs/math:cos(x: clock.s * 3.14159265) : cse
            |> std/store:stored { clock.e: 0.5 - 0.5 * cse }
            |> std/store:stored { clock.h16x: clock.h15x, clock.h16y: clock.h15y, clock.h15x: clock.h14x, clock.h15y: clock.h14y, clock.h14x: clock.h13x, clock.h14y: clock.h13y, clock.h13x: clock.h12x, clock.h13y: clock.h12y }
            |> std/store:stored { clock.h12x: clock.h11x, clock.h12y: clock.h11y, clock.h11x: clock.h10x, clock.h11y: clock.h10y, clock.h10x: clock.h9x, clock.h10y: clock.h9y, clock.h9x: clock.h8x, clock.h9y: clock.h8y, clock.h8x: clock.h7x, clock.h8y: clock.h7y, clock.h7x: clock.h6x, clock.h7y: clock.h6y }
            |> std/store:stored { clock.h6x: clock.h5x, clock.h6y: clock.h5y, clock.h5x: clock.h4x, clock.h5y: clock.h4y, clock.h4x: clock.h3x, clock.h4y: clock.h3y, clock.h3x: clock.h2x, clock.h3y: clock.h2y, clock.h2x: clock.h1x, clock.h2y: clock.h1y, clock.h1x: clock.cx, clock.h1y: clock.cy }
            |> std/store:query(segs)
                ! query sg when sg.id == world.seg
                    |> std/store:stored { clock.cx: (1.0 - clock.e) * (1.0 - clock.e) * sg.x0 + 2.0 * (1.0 - clock.e) * clock.e * sg.mx + clock.e * clock.e * sg.x1, clock.cy: (1.0 - clock.e) * (1.0 - clock.e) * sg.y0 + 2.0 * (1.0 - clock.e) * clock.e * sg.my + clock.e * clock.e * sg.y1 }
            |> if (world.frame == 1)
                | then |> std/store:stored { clock.h1x: clock.cx, clock.h1y: clock.cy, clock.h2x: clock.cx, clock.h2y: clock.cy, clock.h3x: clock.cx, clock.h3y: clock.cy, clock.h4x: clock.cx, clock.h4y: clock.cy, clock.h5x: clock.cx, clock.h5y: clock.cy, clock.h6x: clock.cx, clock.h6y: clock.cy }
                    |> std/store:stored { clock.h7x: clock.cx, clock.h7y: clock.cy, clock.h8x: clock.cx, clock.h8y: clock.cy, clock.h9x: clock.cx, clock.h9y: clock.cy, clock.h10x: clock.cx, clock.h10y: clock.cy, clock.h11x: clock.cx, clock.h11y: clock.cy, clock.h12x: clock.cx, clock.h12y: clock.cy }
                    |> std/store:stored { clock.h13x: clock.cx, clock.h13y: clock.cy, clock.h14x: clock.cx, clock.h14y: clock.cy, clock.h15x: clock.cx, clock.h15y: clock.cy, clock.h16x: clock.cx, clock.h16y: clock.cy }
            |> std/store:stored { clock.surge: 1.0 / (1.0 + ((clock.cx - 586.0) * (clock.cx - 586.0) + (clock.cy - 222.0) * (clock.cy - 222.0)) / 7500.0), clock.pboost: 1.0 / (1.0 + ((clock.cx - 480.0) * (clock.cx - 480.0) / 56000.0 + (clock.cy - 273.0) * (clock.cy - 273.0) / 4800.0)) }
            |> libs/math:sin(x: clock.ph) : s1
            |> libs/math:cos(x: clock.ph) : c1
            |> libs/math:sin(x: clock.ph * 0.75 + 2.1) : s2
            |> libs/math:cos(x: clock.ph * 0.75 + 2.1) : c2
            |> std/store:stored { world.nav: if (world.seg == 2) 2 else if (world.seg == 3) 3 else if (world.seg == 4) 3 else if (world.seg == 5) 3 else 0 }
            // THE SANDWICH, part 1: the frame behind all content
            |> aurora/frame:frame-behind(f, w: 960.0, h: 540.0)
            // CONTENT — replaceable: nav chrome
            |> libs/canvas:draw.clip.push.round(f, x: 44.0, y: 29.0, w: 18.0, h: 18.0, radius: 9.0)
            |> libs/canvas:draw.roundrect(f, x: 44.0, y: 29.0, w: 18.0, h: 18.0, radius: 9.0, r: 0.25, g: 0.78, b: 0.95, a: 1.0)
            |> libs/canvas:draw.gradient.radial(f, x: 38.0, y: 21.0, w: 24.0, h: 24.0, radius: 12.0, cx: 50.0, cy: 33.0, cr: 12.0, r0: 0.45, g0: 0.96, b0: 0.62, a0: 0.95, r1: 0.45, g1: 0.96, b1: 0.62, a1: 0.0)
            |> libs/canvas:draw.gradient.radial(f, x: 48.0, y: 26.0, w: 22.0, h: 22.0, radius: 11.0, cx: 59.0, cy: 37.0, cr: 11.0, r0: 0.98, g0: 0.34, b0: 0.66, a0: 0.95, r1: 0.98, g1: 0.34, b1: 0.66, a1: 0.0)
            |> libs/canvas:draw.gradient.radial(f, x: 42.0, y: 34.0, w: 22.0, h: 22.0, radius: 11.0, cx: 53.0, cy: 45.0, cr: 11.0, r0: 1.0, g0: 0.70, b0: 0.24, a0: 0.95, r1: 1.0, g1: 0.70, b1: 0.24, a1: 0.0)
            |> libs/canvas:draw.roundrect(f, x: 48.5, y: 33.5, w: 9.0, h: 9.0, radius: 4.5, r: 0.018, g: 0.018, b: 0.022, a: 1.0)
            |> libs/canvas:draw.clip.pop(f)
            |> libs/canvas:draw.textface(f, x: 70.0, y: 29.0, size: 15.0, font: world.bold, r: 0.95, g: 0.96, b: 0.98, a: 0.95, text: "UI Moments")
            |> if (world.nav == 0)
                | then |> libs/canvas:draw.roundrect(f, x: 224.0, y: 23.0, w: 66.0, h: 29.0, radius: 14.5, r: 0.13, g: 0.13, b: 0.15, a: 0.90)
            |> if (world.nav == 2)
                | then |> libs/canvas:draw.roundrect(f, x: 371.0, y: 23.0, w: 72.0, h: 29.0, radius: 14.5, r: 0.13, g: 0.13, b: 0.15, a: 0.90)
            |> if (world.nav == 3)
                | then |> libs/canvas:draw.roundrect(f, x: 448.0, y: 23.0, w: 74.0, h: 29.0, radius: 14.5, r: 0.13, g: 0.13, b: 0.15, a: 0.90)
            |> libs/canvas:draw.text(f, x: 238.0, y: 31.0, size: 12.5, r: 0.92, g: 0.93, b: 0.95, a: if (world.nav == 0) 0.95 else 0.52, text: "Home")
            |> libs/canvas:draw.text(f, x: 310.0, y: 31.0, size: 12.5, r: 0.92, g: 0.93, b: 0.95, a: 0.52, text: "Create")
            |> libs/canvas:draw.text(f, x: 387.0, y: 31.0, size: 12.5, r: 0.92, g: 0.93, b: 0.95, a: if (world.nav == 2) 0.95 else 0.52, text: "Library")
            |> libs/canvas:draw.text(f, x: 465.0, y: 31.0, size: 12.5, r: 0.92, g: 0.93, b: 0.95, a: if (world.nav == 3) 0.95 else 0.52, text: "Pricing")
            |> libs/canvas:draw.panel(f, x: 694.0, y: 23.0, w: 30.0, h: 30.0, radius: 15.0, r: 0.08, g: 0.08, b: 0.10, a: 0.85, bw: 0.8, br: 1.0, bg: 1.0, bb: 1.0, ba: 0.12)
            |> libs/canvas:draw.panel(f, x: 704.0, y: 32.5, w: 8.5, h: 8.5, radius: 4.25, r: 0.0, g: 0.0, b: 0.0, a: 0.0, bw: 1.2, br: 0.82, bg: 0.84, bb: 0.88, ba: 0.85)
            |> libs/canvas:draw.bezier(f, x0: 711.2, y0: 39.8, x1: 712.8, y1: 41.4, x2: 714.4, y2: 43.0, w: 1.2, r: 0.82, g: 0.84, b: 0.88, a: 0.85)
            |> libs/canvas:draw.panel(f, x: 734.0, y: 23.0, w: 74.0, h: 30.0, radius: 15.0, r: 0.04, g: 0.04, b: 0.05, a: 0.90, bw: 0.9, br: 1.0, bg: 1.0, bb: 1.0, ba: 0.16)
            |> libs/canvas:draw.text(f, x: 751.0, y: 31.0, size: 12.5, r: 0.94, g: 0.95, b: 0.97, a: 0.90, text: "Sign in")
            |> libs/canvas:draw.roundrect(f, x: 818.0, y: 23.0, w: 94.0, h: 30.0, radius: 15.0, r: 0.98, g: 0.98, b: 0.99, a: 1.0)
            |> libs/canvas:draw.textface(f, x: 836.0, y: 31.0, size: 12.5, font: world.bold, r: 0.06, g: 0.06, b: 0.08, a: 0.98, text: "Start free")
            // Hero
            |> libs/canvas:draw.textface(f, x: clock.hx, y: 116.0, size: 41.0, font: world.bold, r: 0.90, g: 0.91, b: 0.94, a: 0.96, text: "Imagine anything")
            |> libs/canvas:draw.text(f, x: clock.sx, y: 174.0, size: 13.0, r: 0.68, g: 0.70, b: 0.74, a: 0.82, text: "Write, design and compose with UI Moments.")
            // Prompt box + feature cards, both reacting to the comet
            |> aurora/prompt_box:aurora-prompt-box(f, s1, c1, s2, c2, clock.surge, clock.pboost, clock.ph, clock.cx, clock.cy, prompt: "What would you like to create?")
            |> std/store:query(cards)
                ! query cd
                    |> aurora/card:aurora-feature-card(f, cd.x, boost: 1.0 / (1.0 + ((clock.cx - (cd.x + 79.0)) * (clock.cx - (cd.x + 79.0)) + (clock.cy - 404.0) * (clock.cy - 404.0)) / 8500.0) + 0.55 * clock.surge, cd.lx0, cd.ly0, cd.r0, cd.g0, cd.b0, cd.lx1, cd.ly1, cd.r1, cd.g1, cd.b1, clock.cx, clock.cy, icon: cd.id, world.bold, title: if (cd.id == 0) "Instant" else if (cd.id == 1) "Any medium" else if (cd.id == 2) "Together" else "Yours", sub: if (cd.id == 0) "Results in seconds" else if (cd.id == 1) "Text, image, sound" else if (cd.id == 2) "Built for teams" else "Export anywhere")
            // THE SANDWICH, part 2: the comet flies over everything
            |> aurora/comet:comet-draw(f, clock.cx, clock.cy, clock.h1x, clock.h1y, clock.h2x, clock.h2y, clock.h3x, clock.h3y, clock.h4x, clock.h4y, clock.h5x, clock.h5y, clock.h6x, clock.h6y, clock.h7x, clock.h7y, clock.h8x, clock.h8y, clock.h9x, clock.h9y, clock.h10x, clock.h10y, clock.h11x, clock.h11y, clock.h12x, clock.h12y, clock.h13x, clock.h13y, clock.h14x, clock.h14y, clock.h15x, clock.h15y, clock.h16x, clock.h16y)
            |> libs/canvas:draw.bloom(f, threshold: 0.22, radius: 16.0, intensity: 0.85)
            // Scripted 4-beat snapshots when launched with `snap`
            |> if (world.snap == 1)
                | then |> if (world.frame == 148)
                    | then |> libs/canvas:window.snap(path: "/tmp/aurora_nav.bmp")
            |> if (world.snap == 1)
                | then |> if (world.frame == 200)
                    | then |> libs/canvas:window.snap(path: "/tmp/aurora_surge.bmp")
            |> if (world.snap == 1)
                | then |> if (world.frame == 246)
                    | then |> libs/canvas:window.snap(path: "/tmp/aurora.bmp")
            |> if (world.snap == 1)
                | then |> if (world.frame == 282)
                    | then |> libs/canvas:window.snap(path: "/tmp/aurora_arc.bmp")
            |> if (world.snap == 1)
                | then |> if (world.frame == 295)
                    | then |> libs/host:quit()
        ! key-down k when k.code == 53 |> libs/host:quit()
        ! close |> libs/host:quit()
    | done w2 |> libs/canvas:window.close(win: w2) |> std/io:print.ln("aurora: closed")
| err e |> std/io:print.ln("metal init failed: {{ e:s }}")
