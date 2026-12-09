// Parameterized rive render probe: argv = path ab frame out.bmp
import libs/canvas
import kr/rive
import probe
import std/io
import std/args

std/args:all(): av
|> libs/canvas:offscreen.open(width: 640, height: 400, scale: 1.0)
| surf s
    |> libs/canvas:offscreen.clear.color(s, r: 0.10, g: 0.10, b: 0.15)
    |> libs/canvas:offscreen.frame(s)
        ! frame f
            |> libs/canvas:transform.push(f, 1.0, 0.0, 0.0, 1.0, 120.0, 60.0)
            |> kr/rive:open(path: av[1])
            | loaded r
                |> kr/rive:ops(r, ab: @intFromString(av[2]), frame: @intFromString(av[3]))
                    ! op o |> probe:step(o, f)
                    | done n |> std/io:print.ln("ops {{ n:d }}") |> kr/rive:free(r)
            | failed e
                |> std/io:print.ln("open failed")
            |> libs/canvas:transform.pop(f)
        | done _
    |> libs/canvas:offscreen.snap(s, path: av[4])
    |> libs/canvas:offscreen.close(s)
    |> std/io:print.ln("snapped {{ av[4] }}")
| err e |> std/io:print.ln("offscreen init failed: {{ e:s }}")
