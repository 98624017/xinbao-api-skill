"""将 API.md 渲染为单页 HTML。"""
from markdown_it import MarkdownIt

from build_api_docs import ROOT

source = (ROOT / "API.md").read_text(encoding="utf-8")
body = MarkdownIt("commonmark").enable("table").render(source)
page = """<!doctype html>
<html lang="zh-CN">
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>心宝 API 接入参考</title>
<style>
body{max-width:920px;margin:auto;padding:24px 20px 72px;color:#20252b;font:16px/1.7 system-ui,sans-serif;overflow-wrap:anywhere}
h1,h2{line-height:1.4;border-bottom:1px solid #d8dee4;padding-bottom:.3em}
h1{font-size:1.85em}h2{font-size:1.45em;margin-top:1.6em}
h1+p{font-size:.92em}h1+p a{white-space:nowrap}
h3,h4{margin:1.3em 0 .5em}li+li{margin-top:.35em}
a{color:#0969da;text-underline-offset:3px}a[name]{scroll-margin-top:18px}
code{font:.88em/1.55 ui-monospace,Consolas,monospace}
pre,:not(pre)>code{background:#f2f5f8;border-radius:5px}
pre{overflow:auto;padding:16px}pre code{overflow-wrap:normal}
:not(pre)>code{padding:.12em .3em}
table{display:block;overflow:auto;border-collapse:collapse;font-size:.92em}
th,td{padding:7px 12px;border:1px solid #d8dee4;text-align:left}
th,tr:nth-child(even){background:#f6f8fa}td code{white-space:nowrap}
@media(max-width:600px){body{padding:12px 16px 40px}h1{font-size:1.55em}th,td{min-width:6em}}
</style>
<body>
""" + body + "</body></html>\n"

output = ROOT / "dist" / "index.html"
output.parent.mkdir(exist_ok=True)
output.write_bytes(page.encode("utf-8"))
