// emerge — the emergence probe. A session card sits under a circular pane
// on a dark wallpaper; over ~12s the pane condenses out of fog: a milky
// frost disc materializes, then clears through ground glass while the
// glass lens's frost/aberration/rim settle — payload resolving through
// the optics. Everything the pane reads was drawn BEFORE draw.capture;
// the pane is the last thing in the frame besides bloom.
//
//   koruc run emerge.k   (from canvas/tests)
//   sips -s format png /tmp/emerge_*.bmp --out /tmp/emerge_*.png
import libs/host
import libs/canvas
import std/store
import std/io

std/store:new(world) { frame: 0[i64] }
std/store:new(anim) { t: 0.0[f64], app: 0.0[f64], em: 0.0[f64], e: 0.0[f64] }

libs/canvas:window.open(width: 920, height: 640, title: "omni emerge — payload condensing through glass")
| win w |> libs/canvas:window.clear.color(win: w, r: 0.03, g: 0.026, b: 0.02)
        |> libs/canvas:frames(win: w, count: 760)
            ! frame f
                |> std/store:stored { world.frame: world.frame + 1 }
                // t: raw phase; app: fog-disc fade-in (first 12%);
                // em: smoothstepped emergence over [0.15, 0.9]
                |> std/store:stored { anim.t: if (world.frame > 720) 1.0 else @as(f64, @floatFromInt(world.frame)) / 720.0 }
                |> std/store:stored { anim.app: if (anim.t / 0.12 > 1.0) 1.0 else anim.t / 0.12 }
                |> std/store:stored { anim.e: if ((anim.t - 0.15) / 0.75 < 0.0) 0.0 else if ((anim.t - 0.15) / 0.75 > 1.0) 1.0 else (anim.t - 0.15) / 0.75 }
                |> std/store:stored { anim.em: anim.e * anim.e * (3.0 - 2.0 * anim.e) }
                // ---- the world the panes read (all pre-capture) ----
                // wallpaper: warm near-black field, champagne light pools
                |> libs/canvas:draw.gradient(f, x: 0.0, y: 0.0, w: 920.0, h: 640.0, radius: 0.0,
                    x0: 0.0, y0: 0.0, x1: 0.0, y1: 640.0,
                    r0: 0.078, g0: 0.063, b0: 0.043, a0: 1.0,
                    r1: 0.020, g1: 0.017, b1: 0.012, a1: 1.0)
                |> libs/canvas:draw.shadow(f, x: 60.0, y: -180.0, w: 800.0, h: 660.0, radius: 330.0, blur: 320.0, r: 0.91, g: 0.81, b: 0.63, a: 0.016)
                |> libs/canvas:draw.shadow(f, x: 560.0, y: 120.0, w: 520.0, h: 480.0, radius: 240.0, blur: 260.0, r: 0.85, g: 0.70, b: 0.46, a: 0.013)
                |> libs/canvas:draw.shadow(f, x: 180.0, y: 260.0, w: 460.0, h: 420.0, radius: 210.0, blur: 240.0, r: 0.80, g: 0.66, b: 0.42, a: 0.011)
                // the payload — a session card centered on the pane
                |> libs/canvas:draw.roundrect(f, x: 350.0, y: 90.0, w: 380.0, h: 460.0, radius: 26.0, r: 0.070, g: 0.060, b: 0.046, a: 0.96)
                |> libs/canvas:draw.panel(f, x: 350.0, y: 90.0, w: 380.0, h: 460.0, radius: 26.0, r: 0.070, g: 0.060, b: 0.046, a: 0.96,
                    bw: 1.0, br: 0.68, bg: 0.55, bb: 0.38, ba: 0.28)
                |> libs/canvas:draw.text(f, x: 384.0, y: 128.0, size: 17.0, r: 0.91, g: 0.81, b: 0.63, a: 0.95, text: "omni-rough · agent session")
                |> libs/canvas:draw.text(f, x: 384.0, y: 162.0, size: 12.0, r: 0.62, g: 0.56, b: 0.45, a: 0.8, text: "pane emergence probe — glass over capture")
                // diff rows — the AI-coding tell
                |> libs/canvas:draw.roundrect(f, x: 384.0, y: 216.0, w: 312.0, h: 30.0, radius: 8.0, r: 0.16, g: 0.34, b: 0.20, a: 0.55)
                |> libs/canvas:draw.text(f, x: 398.0, y: 223.0, size: 13.0, r: 0.55, g: 0.95, b: 0.62, a: 0.95, text: "+ draw.glass — bezel lens, live")
                |> libs/canvas:draw.roundrect(f, x: 384.0, y: 254.0, w: 312.0, h: 30.0, radius: 8.0, r: 0.36, g: 0.16, b: 0.14, a: 0.50)
                |> libs/canvas:draw.text(f, x: 398.0, y: 261.0, size: 13.0, r: 0.98, g: 0.52, b: 0.45, a: 0.95, text: "- kind-5 atlas stand-in — dead")
                |> libs/canvas:draw.roundrect(f, x: 384.0, y: 292.0, w: 312.0, h: 30.0, radius: 8.0, r: 0.16, g: 0.34, b: 0.20, a: 0.55)
                |> libs/canvas:draw.text(f, x: 398.0, y: 299.0, size: 13.0, r: 0.55, g: 0.95, b: 0.62, a: 0.95, text: "+ frost dial -> mip chain lod")
                |> libs/canvas:draw.roundrect(f, x: 384.0, y: 330.0, w: 312.0, h: 30.0, radius: 8.0, r: 0.30, g: 0.26, b: 0.18, a: 0.60)
                |> libs/canvas:draw.text(f, x: 398.0, y: 337.0, size: 13.0, r: 0.85, g: 0.78, b: 0.64, a: 0.9, text: "  7-tap chromatic split")
                // status row
                |> libs/canvas:draw.roundrect(f, x: 392.0, y: 414.0, w: 12.0, h: 12.0, radius: 6.0, r: 0.35, g: 0.85, b: 0.55, a: 0.9)
                |> libs/canvas:draw.text(f, x: 416.0, y: 410.0, size: 13.0, r: 0.72, g: 0.66, b: 0.54, a: 0.85, text: "session idle — watching drift")
                // ---- the pass split: everything above is the world ----
                |> libs/canvas:draw.capture(f)
                // ---- the pane: fog body, then the glass lens on top ----
                // frost: milky slab that thins to a whisper as em rises
                |> libs/canvas:draw.frost(f, x: 390.0, y: 170.0, w: 300.0, h: 300.0, radius: 150.0,
                    rough: 16.0 - anim.em * 13.0, edge: 14.0, grain: 0.35, milk: 1.0 - anim.em * 0.88,
                    r: 0.55, g: 0.48, b: 0.36, a: anim.app * (1.0 - anim.em * 0.45))
                // glass: the lens — heavy frost+aberration settling to clear
                |> libs/canvas:draw.glass(f, x: 390.0, y: 170.0, w: 300.0, h: 300.0, radius: 150.0,
                    bezel: 26.0, refract: 16.0, rim: 0.15 + 0.6 * anim.em,
                    aberr: 0.12 + 0.63 * (1.0 - anim.em), frost: 3.4 * (1.0 - anim.em), sat: 1.55,
                    r: 1.0, g: 0.95, b: 0.85, a: 0.38 - 0.32 * anim.em)
                // end-of-frame glow so resolved highlights carry
                |> libs/canvas:draw.bloom(f, threshold: 0.55, radius: 14.0, intensity: 0.4)
                |> if (world.frame == 40)
                    | then |> libs/canvas:window.snap(path: "/tmp/emerge_f040.bmp")
                |> if (world.frame == 200)
                    | then |> libs/canvas:window.snap(path: "/tmp/emerge_f200.bmp")
                |> if (world.frame == 380)
                    | then |> libs/canvas:window.snap(path: "/tmp/emerge_f380.bmp")
                |> if (world.frame == 540)
                    | then |> libs/canvas:window.snap(path: "/tmp/emerge_f540.bmp")
                |> if (world.frame == 700)
                    | then |> libs/canvas:window.snap(path: "/tmp/emerge_f700.bmp")
            ! key-down k when k.code == 53 |> libs/host:quit()
            ! close |> libs/host:quit()
            | done w2 |> libs/canvas:window.close(win: w2) |> std/io:print.ln("emerge: closed")
| err e |> std/io:print.ln("metal init failed: {{ e:s }}")
