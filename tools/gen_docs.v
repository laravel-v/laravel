module main

import os

fn esc(s string) string {
	return s.replace('&', '&amp;').replace('<', '&lt;').replace('>', '&gt;')
}

fn inline(s string) string {
	return esc(s).replace('**', '<strong>')
}

fn cells(line string) []string {
	mut out := []string{}
	mut cur := ''
	for ch in line {
		if ch == `|` {
			out << cur.trim_space()
			cur = ''
		} else {
			cur += ch.str()
		}
	}
	if cur.trim_space() != '' {
		out << cur.trim_space()
	}
	return out
}

fn markdown_to_html(md string) string {
	mut out := []string{}
	mut in_code := false
	mut in_list := false
	mut in_table := false
	for raw in md.split('\n') {
		line := raw.trim_right('\r')
		if line.starts_with('```') {
			if in_code {
				out << '</code></pre>'
				in_code = false
			} else {
				out << '<pre><code>'
				in_code = true
			}
			continue
		}
		if in_code {
			out << esc(line)
			continue
		}
		if line.starts_with('|') {
			c := cells(line)
			if all_dashes(c) {
				continue
			}
			if !in_table {
				out << '<table><thead><tr>${c.map('<th>' + inline(it) + '</th>').join('')}</tr></thead><tbody>'
				in_table = true
			} else {
				out << '<tr>${c.map('<td>' + inline(it) + '</td>').join('')}</tr>'
			}
			continue
		} else if in_table {
			out << '</tbody></table>'
			in_table = false
		}
		if line.starts_with('# ') {
			out << '<h1>${inline(line[2..])}</h1>'
		} else if line.starts_with('## ') {
			out << '<h2>${inline(line[3..])}</h2>'
		} else if line.starts_with('### ') {
			out << '<h3>${inline(line[4..])}</h3>'
		} else if line.starts_with('- ') {
			if !in_list {
				out << '<ul>'
				in_list = true
			}
			out << '<li>${inline(line[2..])}</li>'
		} else {
			if in_list {
				out << '</ul>'
				in_list = false
			}
			if line.trim_space() == '' {
				out << '<br>'
			} else {
				out << '<p>${inline(line)}</p>'
			}
		}
	}
	if in_list {
		out << '</ul>'
	}
	if in_table {
		out << '</tbody></table>'
	}
	return out.join('\n')
}

fn all_dashes(cells []string) bool {
	for c in cells {
		if c.len == 0 {
			continue
		}
		mut dashed := true
		for ch in c {
			if !(ch == `-` || ch == `:`) {
				dashed = false
				break
			}
		}
		if !dashed {
			return false
		}
	}
	return true
}

const css = '
:root{--accent:#2563eb;--bg:#fff;--text:#1f2937;--muted:#6b7280;--border:#e5e7eb;--code:#f3f4f6}
*{box-sizing:border-box}
body{margin:0;font:16px/1.65 -apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,sans-serif;color:var(--text);background:var(--bg)}
header{height:64px;border-bottom:1px solid var(--border);display:flex;align-items:center;padding:0 24px;position:sticky;top:0;background:#fff;z-index:10}
header .brand{font-weight:700;font-size:20px;color:var(--accent);text-decoration:none}
header .tag{margin-left:12px;color:var(--muted);font-size:14px}
header .spacer{flex:1}
header a{color:var(--muted);text-decoration:none;margin-left:20px}
.layout{display:flex;max-width:1200px;margin:0 auto}
nav{width:240px;padding:32px 24px;border-right:1px solid var(--border);position:sticky;top:64px;height:calc(100vh - 64px);overflow:auto}
nav h4{font-size:12px;text-transform:uppercase;letter-spacing:.08em;color:var(--muted);margin:0 0 12px}
nav a{display:block;padding:6px 0;color:var(--text);text-decoration:none;font-size:14px}
nav a:hover{color:var(--accent)}
main{padding:32px 40px;flex:1;min-width:0}
h1{font-size:32px;margin-top:0}
h2{font-size:24px;margin-top:40px;padding-top:8px;border-top:1px solid var(--border)}
h3{font-size:19px;margin-top:28px}
a{color:var(--accent)}
pre{background:var(--code);padding:16px;border-radius:8px;overflow:auto}
code{font-family:ui-monospace,SFMono-Regular,Menlo,monospace;font-size:14px}
table{border-collapse:collapse;width:100%;margin:20px 0}
th,td{border:1px solid var(--border);padding:8px 12px;text-align:left}
th{background:#f9fafb}
li{margin:4px 0}
@media(max-width:800px){nav{display:none}main{padding:24px}}
'

fn page(title string, nav string, content string) string {
	return '<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Laravel V - ${title}</title><style>${css}</style></head><body><header><a class="brand" href="index.html">Laravel V</a><span class="tag">Docs</span><span class="spacer"></span><a href="https://github.com/laravel-v/laravel">GitHub</a></header><div class="layout"><nav>${nav}</nav><main>${content}</main></div></body></html>'
}

fn main() {
	os.mkdir_all('site') or { panic(err) }
	files := os.ls('docs') or { []string{} }
	mut nav_links := ['<a href="index.html">Introduction</a>']
	mut pages := []string{}
	for file in files {
		if !file.ends_with('.md') {
			continue
		}
		name := file.all_before('.md')
		nav_links << '<a href="${name}.html">${name}</a>'
		pages << name
	}
	nav := '<h4>Getting Started</h4>' + nav_links.join('') + '<h4>Reference</h4><a href="api.html">api</a>'
	for file in files {
		if !file.ends_with('.md') {
			continue
		}
		name := file.all_before('.md')
		content := os.read_file('docs/${file}') or { continue }
		os.write_file('site/${name}.html', page(name, nav, markdown_to_html(content))) or { panic(err) }
	}
	readme := os.read_file('README.md') or { '' }
	home := markdown_to_html(readme) + '<h2>Documentation</h2><ul>' + pages.map('<li><a href="${it}.html">${it}</a></li>').join('') + '</ul>'
	os.write_file('site/index.html', page('Documentation', nav, home)) or { panic(err) }
	println('generated ${pages.len} docs pages')
}