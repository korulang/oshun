// S11a — svg d-attribute probe. Parses one path `d` string and draws it
// through path.* + draw.path, so the SVG painting model is exercised
// end-to-end with no XML, no bridge and no kind registration yet.
//
// The parser is a Zig proc on the same seam the canvas uses for its own
// path verbs (koru_libs.koru_canvas.path_*_event.handler) — see the
// emitted output_emitted.zig: path_probe.k compiles every path.move/line/
// quad/cubic/close into exactly that call shape, so a proc can drive the
// same handles directly.
//
// Covered: M/m L/l H/h V/v C/c S/s Q/q T/t Z/z (S/T reflect the previous
// control point per spec). NOT covered yet: A/a (arc) — no path.arc verb
// exists; endpoint→cubic conversion is the next slice. See
// docs/svg-surface-map.md.
import libs/canvas
import std/io

pub tor svg-build { p: i64, d: string }

proc svg-build|zig {
    const std = @import("std");
    const canvas = koru_libs.koru_canvas;

    const S = struct {
        fn isSep(c: u8) bool {
            return c == ' ' or c == ',' or c == '\n' or c == '\r' or c == '\t';
        }
        fn skip(s: []const u8, i: *usize) void {
            while (i.* < s.len and isSep(s[i.*])) i.* += 1;
        }
        fn num(s: []const u8, i: *usize) ?f64 {
            skip(s, i);
            const start = i.*;
            if (i.* < s.len and (s[i.*] == '-' or s[i.*] == '+')) i.* += 1;
            var digits = false;
            while (i.* < s.len and ((s[i.*] >= '0' and s[i.*] <= '9') or s[i.*] == '.')) : (i.* += 1) {
                if (s[i.*] != '.') digits = true;
            }
            if (!digits) {
                i.* = start;
                return null;
            }
            return std.fmt.parseFloat(f64, s[start..i.*]) catch null;
        }
    };

    var i: usize = 0;
    var cx: f64 = 0;
    var cy: f64 = 0;
    var sx: f64 = 0;
    var sy: f64 = 0;
    // last control point, for S (cubic) and T (quad) reflection
    var lcx: f64 = 0;
    var lcy: f64 = 0;
    var lqx: f64 = 0;
    var lqy: f64 = 0;
    var op: u8 = 0;

    while (true) {
        S.skip(d, &i);
        if (i >= d.len) break;

        const ch = d[i];
        if ((ch >= 'A' and ch <= 'Z') or (ch >= 'a' and ch <= 'z')) {
            op = ch;
            i += 1;
        } else if (op == 'M') {
            op = 'L';
        } else if (op == 'm') {
            op = 'l';
        }

        const rel = (op >= 'a' and op <= 'z');

        switch (op) {
            'M', 'm' => {
                const x = S.num(d, &i) orelse break;
                const y = S.num(d, &i) orelse break;
                cx = if (rel) cx + x else x;
                cy = if (rel) cy + y else y;
                sx = cx;
                sy = cy;
                _ = canvas.path_move_event.handler(.{ .p = p, .x = cx, .y = cy });
            },
            'L', 'l' => {
                const x = S.num(d, &i) orelse break;
                const y = S.num(d, &i) orelse break;
                cx = if (rel) cx + x else x;
                cy = if (rel) cy + y else y;
                _ = canvas.path_line_event.handler(.{ .p = p, .x = cx, .y = cy });
            },
            'H', 'h' => {
                const x = S.num(d, &i) orelse break;
                cx = if (rel) cx + x else x;
                _ = canvas.path_line_event.handler(.{ .p = p, .x = cx, .y = cy });
            },
            'V', 'v' => {
                const y = S.num(d, &i) orelse break;
                cy = if (rel) cy + y else y;
                _ = canvas.path_line_event.handler(.{ .p = p, .x = cx, .y = cy });
            },
            'C', 'c' => {
                const c1x = S.num(d, &i) orelse break;
                const c1y = S.num(d, &i) orelse break;
                const c2x = S.num(d, &i) orelse break;
                const c2y = S.num(d, &i) orelse break;
                const x = S.num(d, &i) orelse break;
                const y = S.num(d, &i) orelse break;
                const ax = if (rel) cx + c1x else c1x;
                const ay = if (rel) cy + c1y else c1y;
                const bx = if (rel) cx + c2x else c2x;
                const by = if (rel) cy + c2y else c2y;
                cx = if (rel) cx + x else x;
                cy = if (rel) cy + y else y;
                lcx = bx;
                lcy = by;
                _ = canvas.path_cubic_event.handler(.{ .p = p, .c1x = ax, .c1y = ay, .c2x = bx, .c2y = by, .x = cx, .y = cy });
            },
            'S', 's' => {
                const c2x = S.num(d, &i) orelse break;
                const c2y = S.num(d, &i) orelse break;
                const x = S.num(d, &i) orelse break;
                const y = S.num(d, &i) orelse break;
                // reflect the previous cubic control point about the current point
                const ax = 2.0 * cx - lcx;
                const ay = 2.0 * cy - lcy;
                const bx = if (rel) cx + c2x else c2x;
                const by = if (rel) cy + c2y else c2y;
                cx = if (rel) cx + x else x;
                cy = if (rel) cy + y else y;
                lcx = bx;
                lcy = by;
                _ = canvas.path_cubic_event.handler(.{ .p = p, .c1x = ax, .c1y = ay, .c2x = bx, .c2y = by, .x = cx, .y = cy });
            },
            'Q', 'q' => {
                const qx = S.num(d, &i) orelse break;
                const qy = S.num(d, &i) orelse break;
                const x = S.num(d, &i) orelse break;
                const y = S.num(d, &i) orelse break;
                const ax = if (rel) cx + qx else qx;
                const ay = if (rel) cy + qy else qy;
                cx = if (rel) cx + x else x;
                cy = if (rel) cy + y else y;
                lqx = ax;
                lqy = ay;
                _ = canvas.path_quad_event.handler(.{ .p = p, .cx = ax, .cy = ay, .x = cx, .y = cy });
            },
            'T', 't' => {
                const x = S.num(d, &i) orelse break;
                const y = S.num(d, &i) orelse break;
                const ax = 2.0 * cx - lqx;
                const ay = 2.0 * cy - lqy;
                cx = if (rel) cx + x else x;
                cy = if (rel) cy + y else y;
                lqx = ax;
                lqy = ay;
                _ = canvas.path_quad_event.handler(.{ .p = p, .cx = ax, .cy = ay, .x = cx, .y = cy });
            },
            'Z', 'z' => {
                _ = canvas.path_close_event.handler(.{ .p = p });
                cx = sx;
                cy = sy;
            },
            else => {
                // unsupported command letter (A/a): stop, leave what parsed
                break;
            },
        }
    }
}

// Force the path verbs to be emitted: koru_canvas only carries the
// event structs this translation unit reaches, and the proc below calls
// them from Zig where Koru cannot see the reference. One throwaway
// handle, freed immediately.
libs/canvas:path.open() : warm
|> libs/canvas:path.move(p: warm, x: 0.0, y: 0.0)
|> libs/canvas:path.line(p: warm, x: 1.0, y: 0.0)
|> libs/canvas:path.quad(p: warm, cx: 1.0, cy: 1.0, x: 2.0, y: 0.0)
|> libs/canvas:path.cubic(p: warm, c1x: 0.0, c1y: 0.0, c2x: 1.0, c2y: 1.0, x: 2.0, y: 2.0)
|> libs/canvas:path.close(p: warm)
|> libs/canvas:path.free(p: warm)

libs/canvas:offscreen.open(width: 640, height: 400, scale: 2.0)
| surf s |> libs/canvas:offscreen.clear.color(s, r: 0.10, g: 0.10, b: 0.15)
         |> libs/canvas:offscreen.frame(s)
             ! frame f
                 // abs M/L/Z triangle · rel m/q/l/z blob · abs C + S wave
                 |> libs/canvas:path.open() : ph
                     |> svg-build(p: ph, d: "M 80 40 L 40 140 L 120 140 Z m 120 20 q 80 -40 160 0 l 0 140 l -120 0 z M 60 320 C 160 240 260 360 360 320 S 560 240 620 320")
                     |> libs/canvas:draw.path(f, p: ph, fr: 0.95, fg: 0.75, fb: 0.3, fa: 1.0, sr: 0.9, sg: 0.45, sb: 0.1, sa: 1.0, sw: 2.5, join: 1, cap: 1, evenodd: 0)
             | done _
         |> libs/canvas:offscreen.snap(s, path: "/tmp/svg_probe.bmp")
         |> libs/canvas:offscreen.close(s)
         |> std/io:print.ln("svg_probe: snapped + closed")
| err e |> std/io:print.ln("metal offscreen init failed: {{ e:s }}")
