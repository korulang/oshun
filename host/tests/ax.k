// Generic AX probe — focused element existence and string-attribute reads.
// Prints structural role information only; text values are deliberately not
// dumped because they can carry private document content.
//
//   koruc run host/tests/ax.k

import libs/host
import std/io

libs/host:ax.system
| system sys
    |> libs/host:ax.focused(system: sys)
        | element el
            |> libs/host:ax.attr-string(element: el, name: "AXRole")
                | ok role |> std/io:print.ln("ax focused role: {{ role:s }}")
                    |> std/io:free(content: role)
                    |> libs/host:ax.release(element: el)
                    |> libs/host:ax.release(element: sys)
                    |> std/io:print.ln("ax: released")
                | denied |> std/io:print.ln("ax role: denied")
                    |> libs/host:ax.release(element: el)
                    |> libs/host:ax.release(element: sys)
                | unsupported |> std/io:print.ln("ax role: unsupported")
                    |> libs/host:ax.release(element: el)
                    |> libs/host:ax.release(element: sys)
                | empty |> std/io:print.ln("ax role: empty")
                    |> libs/host:ax.release(element: el)
                    |> libs/host:ax.release(element: sys)
                | wrong-type |> std/io:print.ln("ax role: wrong type")
                    |> libs/host:ax.release(element: el)
                    |> libs/host:ax.release(element: sys)
                | err e |> std/io:print.ln("ax role err: {{ e:d }}")
                    |> libs/host:ax.release(element: el)
                    |> libs/host:ax.release(element: sys)
        | denied |> std/io:print.ln("ax focused: denied")
            |> libs/host:ax.release(element: sys)
        | empty |> std/io:print.ln("ax focused: empty")
            |> libs/host:ax.release(element: sys)
        | err e2 |> std/io:print.ln("ax focused err: {{ e2:d }}")
            |> libs/host:ax.release(element: sys)
| err e3 |> std/io:print.ln("ax system err: {{ e3:s }}")
