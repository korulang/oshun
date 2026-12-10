// svg_scene — parse a real .svg file with koru/xml and draw it through
// libs/canvas. This is the scene-mapping step after S11a's d-parser:
// viewBox-less (1:1) documents with groups, transforms, rect/circle/path,
// solid fills/strokes and opacity. Text, gradients, clips and arcs are
// out of scope here.
//
// File read is a proc of its own (std/fs has no whole-file read tor yet),
// so the document lives on disk and can be edited and re-rendered —
// the round-trip the surface wants.
import koru/xml
import libs/canvas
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

std/store:new(omni) { doc: 0[i64] }

file-read(path: "/Users/larsde/src/omni/rough/schematic-01.svg") : svgtext
|> koru/xml:parse(text: svgtext) : doc
|> std/io:free(content: svgtext)
|> std/store:stored { omni.doc: doc }
|> std/io:print.ln(text: "doc={{ doc:d }}")

libs/canvas:offscreen.open(width: 540, height: 1080, scale: 1.0)
| surf s |> libs/canvas:offscreen.clear.color(s, r: 0.03, g: 0.03, b: 0.02)
         |> libs/canvas:offscreen.frame(s)
             ! frame f
                 |> koru/svg:warm(f)
                 |> koru/svg:render(omni.doc, f, scale: 0.5, ox: 0.0, oy: 0.0) : n
                 |> std/io:print.ln(text: "drew={{ n:d }}")
             | done _
         |> libs/canvas:offscreen.snap(s, path: "/tmp/svg_scene.bmp")
         |> libs/canvas:offscreen.close(s)
         |> std/io:print.ln("svg_scene: snapped")
| err e |> std/io:print.ln("metal init failed: {{ e:s }}")
