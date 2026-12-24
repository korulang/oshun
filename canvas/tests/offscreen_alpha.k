// macOS Metal readback. Check the untouched default, two transparent frames,
// and restoration of opaque clears on the same surface.
import libs/canvas
import std/io

libs/canvas:offscreen.open(width: 256, height: 64, scale: 1.0)
| surf s |> for(0..4)
    ! each i
        |> if (i == 1)
            | then |> libs/canvas:offscreen.clear.transparent(s)
        |> if (i == 3)
            | then |> libs/canvas:offscreen.clear.color(s, r: 0.0, g: 0.0, b: 1.0)
        |> libs/canvas:offscreen.frame(s)
            ! frame f
                |> libs/canvas:draw.rect(f, x: 8.0, y: 8.0, w: 12.0, h: 12.0, r: 1.0, g: 0.0, b: 0.0, a: 0.5)
                |> libs/canvas:draw.text(f, x: 32.0, y: 10.0, size: 24.0, r: 1.0, g: 1.0, b: 1.0, a: 1.0, text: "alpha")
            | done _
        |> libs/canvas:offscreen.pixels(s): px
        |> check(px, index: i)
    |> libs/canvas:offscreen.close(s)
    |> std/io:print.ln("PASS offscreen alpha")
| err e |> fail(reason: e)

tor fail { reason: string }
proc fail|zig {
    @panic(reason);
}

tor check { px: string, index: usize }
proc check|zig {
    if (px.len != 256 * 64 * 4) @panic("unexpected BGRA size");
    if (index == 0 or index == 3) {
        if (px[3] != 255) @panic("expected opaque clear");
        if (index == 3 and px[0] != 255) @panic("expected blue clear");
        return;
    }
    if (@as(u32, @bitCast(px[0..4].*)) != 0) @panic("expected transparent black");
    const red = px[(12 * 256 + 12) * 4..];
    if (red[0] != 0 or red[1] != 0 or red[2] != red[3] or red[3] < 127 or red[3] > 128)
        @panic("expected premultiplied half-red");
    var solid = false;
    var edge = false;
    for (0..256 * 64) |i| {
        if (i % 256 < 28) continue;
        const p = px[i * 4..];
        if (p[0] != p[3] or p[1] != p[3] or p[2] != p[3])
            @panic("expected premultiplied white text");
        if (p[3] == 255) solid = true;
        if (p[3] > 0 and p[3] < 255) edge = true;
    }
    if (!solid or !edge) @panic("missing glyph interior or antialiasing");
}
