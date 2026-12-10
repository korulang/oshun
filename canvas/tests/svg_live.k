// svg_live — the schematic in a real window on the surface.
// Same path as svg_scene.k, but windowed: parse the file once, draw it
// every frame through koru/svg. Snap at frame 30, quit at 40 (scripted
// twin), or hold the window with `live`.
import libs/canvas
import libs/host
import koru/xml
import koru/svg
import std/io
import std/store

pub tor file-read { path: string } -> string<std/io:allocated!>

proc file-read|zig {
    const std = @import("std");
    const alloc = koru_allocator();
    const data = std.fs.cwd().readFileAlloc(alloc, path, 8 * 1024 * 1024) catch return "";
    return data;
}

std/store:new(omni) { doc: 0[i64], frame: 0[i64] }

file-read(path: "/Users/larsde/src/omni/rough/schematic-01.svg") : svgtext
|> koru/xml:parse(text: svgtext) : doc
|> std/io:free(content: svgtext)
|> std/store:stored { omni.doc: doc }
|> std/io:print.ln(text: "svg_live: doc={{ doc:d }}")

libs/canvas:window.open(width: 620, height: 1120, title: "omni — svg scene")
| win w |> libs/canvas:window.clear.color(win: w, r: 0.03, g: 0.03, b: 0.02)
        |> libs/canvas:frames(win: w, count: 9999)
            ! frame f
                |> std/store:stored { omni.frame: omni.frame + 1 }
                |> libs/canvas:window.clear.color(win: w, r: 0.03, g: 0.03, b: 0.02)
                |> koru/svg:warm(f)
                |> koru/svg:render(omni.doc, f, scale: 0.5, ox: 40.0, oy: 20.0) : _
                |> if (omni.frame == 30)
                    | then |> libs/canvas:window.snap(path: "/tmp/svg_live.bmp")
                |> if (omni.frame == 40)
                    | then |> libs/host:quit()
            ! close |> libs/host:quit()
            | done w2 |> libs/canvas:window.close(win: w2)
| err e |> std/io:print.ln("metal init failed: {{ e:s }}")
