// Parameterized rive render probe: argv = path ab frame out.bmp
import libs/canvas
import kr/rive
import probe
import std/io
import std/args
import std/string

std/args:all(): av
|> std/string:parse-int(s: av[2])
| ok ab
    |> std/string:parse-int(s: av[3])
    | ok fr
        |> libs/canvas:offscreen.open(width: 640, height: 400, scale: 1.0)
        | surf s
            |> libs/canvas:offscreen.clear.color(s, r: 0.10, g: 0.10, b: 0.15)
            |> libs/canvas:offscreen.frame(s)
                ! frame f
                    |> libs/canvas:transform.push(f, a: 1.0, b: 0.0, c: 0.0, d: 1.0, e: 120.0, g: 60.0)
                    |> kr/rive:open(path: av[1])
                    | loaded r
                        |> kr/rive:ops(r, ab, frame: fr)
                            ! op o |> probe:step(o, f)
                            | done n |> std/io:print.ln("ops {{ n:d }}") |> kr/rive:free(r)
                    | failed e
                        |> std/io:print.ln("open failed")
                    |> libs/canvas:transform.pop(f)
                | done _
            |> libs/canvas:offscreen.snap(s, path: av[4])
            |> libs/canvas:offscreen.close(s)
            |> std/io:print.ln("snapped {{ av[4]:s }}")
        | err e |> std/io:print.ln("offscreen init failed: {{ e:s }}")
    | err e |> std/io:print.ln("bad frame arg")
| err e |> std/io:print.ln("bad ab arg")
