// xml_probe — smoke test for koru/xml across the awkward corners:
// PI, DOCTYPE with internal subset, comment, CDATA, single quotes,
// self-closing tags, entity decoding, nested children.
import koru/xml
import std/io

koru/xml:parse(text: "<?xml version=\"1.0\"?><!DOCTYPE svg [<!ENTITY e \"v\">]><!-- note --><svg viewBox='0 0 10 10'><g id=\"a\"><path d=\"M 0 0 L 10 0\" fill=\"#fff\"/><circle cx=\"5\" cy=\"5\" r=\"2\"/></g><text><![CDATA[raw <tag> & stuff]]></text></svg>") : doc
|> koru/xml:tag(n: doc) : rt
      |> koru/xml:attr(n: doc, key: "viewBox") : vb
      |> koru/xml:child-count(n: doc) : c
      |> koru/xml:child(n: doc, i: 0) : g
      |> koru/xml:child-count(n: g) : gc
      |> koru/xml:child(n: g, i: 0) : p
      |> koru/xml:attr(n: p, key: "d") : pd
      |> koru/xml:child(n: doc, i: 1) : t
      |> koru/xml:text(n: t) : tt
      |> std/io:print.ln(text: "root={{ rt:s }} viewBox=[{{ vb:s }}] kids={{ c:d }} gkids={{ gc:d }} d=[{{ pd:s }}] cdata=[{{ tt:s }}] nodes={{ doc:d }}")
