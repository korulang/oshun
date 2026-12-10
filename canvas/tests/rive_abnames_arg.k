// Parameterized abnames lister: argv[1] = .riv path -> prints artboard idx/name/w/h.
import kr/rive
import std/io
import std/args

std/args:all(): av
|> kr/rive:open(path: av[1])
| loaded r
    |> kr/rive:abnames(r)
    |> kr/rive:free(r)
| failed e |> std/io:print.ln("open failed {{ e:s }}")
