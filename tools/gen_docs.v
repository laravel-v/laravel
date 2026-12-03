module main

import os

fn escape_html(s string) string {
	return s.replace('&', '&amp;').replace('<', '&lt;').replace('>', '&gt;')
}

fn inline(s string) string {
	return escape_html(s)
}

fn markdown_to_html(md string) string {
	mut out := []string{}
	mut in_code := false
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
			out << escape_html(line)
			continue
		}
		if line.starts_with('# ') {
			out << '<h1>${inline(line[2..])}</h1>'
		} else if line.starts_with('## ') {
			out << '<h2>${inline(line[3..])}</h2>'
		} else if line.starts_with('### ') {
			out << '<h3>${inline(line[4..])}</h3>'
		} else if line.starts_with('- ') {
			out << '<li>${inline(line[2..])}</li>'
		} else if line.trim_space() == '' {
			out << '<br>'
		} else {
			out << '<p>${inline(line)}</p>'
		}
	}
	return out.join('\n')
}

fn main() {
	os.mkdir_all('site') or { panic(err) }
	files := os.ls('docs') or { []string{} }
	mut nav := ['<a href="index.html">Home</a>']
	mut body := []string{}
	for file in files {
		if !file.ends_with('.md') {
			continue
		}
		name := file.all_before('.md')
		nav << '<a href="${name}.html">${name}</a>'
		content := os.read_file('docs/${file}') or { continue }
		html := '<!doctype html><html><head><meta charset="utf-8"><title>Laravel V - ${name}</title><style>body{font:16px system-ui;max-width:900px;margin:2em auto;padding:0 1em;color:#222}nav a{margin-right:1em}pre{background:#f4f4f4;padding:1em;overflow:auto}</style></head><body><nav>${nav.join(' | ')}</nav>${markdown_to_html(content)}</body></html>'
		os.write_file('site/${name}.html', html) or { panic(err) }
		body << '<li><a href="${name}.html">${name}</a></li>'
	}
	readme := os.read_file('README.md') or { '' }
	index := '<!doctype html><html><head><meta charset="utf-8"><title>Laravel V</title><style>body{font:16px system-ui;max-width:900px;margin:2em auto;padding:0 1em;color:#222}nav a{margin-right:1em}pre{background:#f4f4f4;padding:1em;overflow:auto}</style></head><body><nav>${nav.join(' | ')}</nav>${markdown_to_html(readme)}<h2>Docs</h2><ul>${body.join('')}</ul></body></html>'
	os.write_file('site/index.html', index) or { panic(err) }
	println('generated ${files.len} docs pages')
}