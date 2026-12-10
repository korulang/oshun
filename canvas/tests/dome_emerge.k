// dome_emerge — the facade probe. A photograph lies flat on the wallpaper;
// over ~10s a circular pane "inflates": glass bezel refraction, radial
// spherical shading, a specular kiss upper-left, rim light — the fake
// hemisphere, built only from existing verbs (no new shader kind yet).
// bulge b: 0 = plain picture, 1 = full dome read.
//
//   koruc run dome_emerge.k   (from canvas/tests)
//   sips -s format png /tmp/dome_*.bmp --out /tmp/dome_*.png
import libs/host
import libs/canvas
import std/store
import std/io

std/store:new(world) { frame: 0[i64], tex: 0[i64] }
std/store:new(anim) { b: 0.0[f64], app: 0.0[f64], r: 0.0[f64] }

libs/canvas:window.open(width: 920, height: 640, title: "omni dome — picture inflating to hemisphere")
| win w |> libs/canvas:window.clear.color(win: w, r: 0.03, g: 0.026, b: 0.02)
        |> libs/canvas:image.load(win: w, path: "/Users/larsde/src/oshun/canvas/tests/assets/dome_backdrop.jpg")
            | img tx |> std/store:stored { world.tex: tx }
            | err e |> std/io:print.ln("image failed: {{ e:s }}")
        |> libs/canvas:frames(win: w, count: 700)
            ! frame f
                |> std/store:stored { world.frame: world.frame + 1 }
                // b: bulge 0->1 smoothstepped over frames 40..640;
                |> std/store:stored { anim.r: if (world.frame < 40) 0.0 else if (@as(f64, @floatFromInt(world.frame - 40)) / 600.0 > 1.0) 1.0 else @as(f64, @floatFromInt(world.frame - 40)) / 600.0 }
                |> std/store:stored { anim.b: anim.r * anim.r * (3.0 - 2.0 * anim.r) }
                // app: pane materializes over the first 8%
                |> std/store:stored { anim.app: if (@as(f64, @floatFromInt(world.frame)) / 56.0 > 1.0) 1.0 else @as(f64, @floatFromInt(world.frame)) / 56.0 }
                |> libs/canvas:draw.gradient(f, x: 0.0, y: 0.0, w: 920.0, h: 640.0, radius: 0.0,
                    x0: 0.0, y0: 0.0, x1: 0.0, y1: 640.0,
                    r0: 0.075, g0: 0.061, b0: 0.042, a0: 1.0,
                    r1: 0.018, g1: 0.015, b1: 0.011, a1: 1.0)
                |> libs/canvas:draw.shadow(f, x: 40.0, y: -160.0, w: 840.0, h: 660.0, radius: 330.0, blur: 320.0, r: 0.91, g: 0.81, b: 0.63, a: 0.015)
                |> libs/canvas:draw.shadow(f, x: 480.0, y: 140.0, w: 560.0, h: 500.0, radius: 250.0, blur: 260.0, r: 0.85, g: 0.70, b: 0.46, a: 0.012)
                // THE PICTURE — flat on the wallpaper, the thing that domes
                |> if (world.tex > 0)
                    | then |> libs/canvas:draw.imagecover(f, world.tex, x: 170.0, y: 100.0, w: 580.0, h: 440.0)
                // freeze the world; the dome reads it
                |> libs/canvas:draw.capture(f)
                // THE DOME — kind 12: hemisphere glass, bulge 0->1
                |> libs/canvas:draw.dome(f, x: 280.0, y: 150.0, w: 360.0, h: 360.0, radius: 180.0,
                    bulge: anim.b, refract: 18.0, rim: 0.7, frost: 2.0 * (1.0 - anim.b),
                    spec: 1.2, chroma: 0.5, sat: 1.5,
                    r: 1.0, g: 0.96, b: 0.88, a: 0.12 * anim.app)
                |> libs/canvas:draw.bloom(f, threshold: 0.6, radius: 12.0, intensity: 0.35)
                |> if (world.frame == 60)
                    | then |> libs/canvas:window.snap(path: "/tmp/dome_f060.bmp")
                |> if (world.frame == 260)
                    | then |> libs/canvas:window.snap(path: "/tmp/dome_f260.bmp")
                |> if (world.frame == 460)
                    | then |> libs/canvas:window.snap(path: "/tmp/dome_f460.bmp")
                |> if (world.frame == 660)
                    | then |> libs/canvas:window.snap(path: "/tmp/dome_f660.bmp")
            ! key-down k when k.code == 53 |> libs/host:quit()
            ! close |> libs/host:quit()
            | done w2 |> libs/canvas:window.close(win: w2) |> std/io:print.ln("dome_emerge: closed")
| err e |> std/io:print.ln("metal init failed: {{ e:s }}")
