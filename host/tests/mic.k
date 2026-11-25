// Mic spike — input-only AUHAL capture: start, hold/resume once, wait,
// read the level window, drain the ring through the 16kHz resample, stop.
// The unit negotiates native-rate f32 mono at capture or refuses loudly
// (err = OSStatus*100+step); mic.read/dump carry whistle's 16kHz contract.
//   koruc run host/tests/mic.k

import libs/host
import std/io
import std/time

libs/host:mic.start()
| live m |> libs/host:mic.hold(mic: m): holdst
    |> if (holdst != 0)
        | then |> std/io:print.ln("hold err: {{ holdst:d }}")
    |> std/time:sleep-ms(ms: 100)
    |> libs/host:mic.resume(mic: m): resumest
    |> if (resumest != 0)
        | then |> std/io:print.ln("resume err: {{ resumest:d }}")
    |> std/time:sleep-ms(ms: 500)
    |> libs/host:mic.level(mic: m, window: 4000) : lv
    |> std/io:print.ln("level: {{ lv:f }}")
    |> libs/host:mic.dump(mic: m, path: "/tmp/mic_dump.f32", max: 16000)
        | ok |> std/io:print.ln("dumped ring to /tmp/mic_dump.f32")
            |> libs/host:mic.stop(mic: m) |> std/io:print.ln("mic: stopped")
        | err e |> std/io:print.ln("dump failed: {{ e:s }}") |> libs/host:mic.stop(mic: m)
| err st |> std/io:print.ln("mic.start refused: {{ st:d }}")
