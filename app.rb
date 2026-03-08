require "sinatra"
require "redcarpet"
require "rouge"
require "rouge/plugins/redcarpet"
require "pathname"

DOC_ROOT = Pathname.new(ARGV[0] || ".").expand_path
PORT = (ARGV[1] || 4567).to_i

unless DOC_ROOT.directory?
  abort "Error: #{DOC_ROOT} is not a directory"
end

set :port, PORT

puts "Serving markdown files from: #{DOC_ROOT}"

class HTMLWithRouge < Redcarpet::Render::HTML
  include Rouge::Plugins::Redcarpet

  def rouge_formatter(lexer)
    Rouge::Formatters::HTMLInline.new(Rouge::Themes::Github.new)
  end
end

renderer = HTMLWithRouge.new(
  hard_wrap: true,
  link_attributes: {target: "_blank"},
  with_toc_data: true
)

MARKDOWN = Redcarpet::Markdown.new(renderer,
  autolink: true,
  tables: true,
  fenced_code_blocks: true,
  strikethrough: true,
  highlight: true,
  superscript: true,
  footnotes: true
)

helpers do
  def safe_path(relative)
    requested = (DOC_ROOT / relative).expand_path
    unless requested.to_s.start_with?(DOC_ROOT.to_s)
      halt 403, "Access denied"
    end
    requested
  end

  def breadcrumbs(relative)
    parts = relative.split("/").reject(&:empty?)
    crumbs = [%(<a href="/">Home</a>)]
    parts.each_with_index do |part, i|
      path = parts[0..i].join("/")
      crumbs << %(<a href="/browse/#{path}">#{part}</a>)
    end
    crumbs.join(" / ")
  end
end

get "/" do
  redirect "/browse/"
end

get "/browse/?*" do
  relative = params["splat"].first || ""
  path = safe_path(relative)

  halt 404, "Not found" unless path.exist?

  if path.directory?
    entries = path.children.sort_by { |c| [c.directory? ? 0 : 1, c.basename.to_s.downcase] }

    dirs = entries.select(&:directory?).map do |d|
      name = d.basename.to_s
      browse_path = relative.empty? ? name : "#{relative}/#{name}"
      { name: name, path: browse_path }
    end

    files = entries.select { |f| f.file? && f.extname.downcase.match?(/\.md|\.markdown/) }.map do |f|
      name = f.basename.to_s
      view_path = relative.empty? ? name : "#{relative}/#{name}"
      { name: name, path: view_path }
    end

    erb :directory, locals: { dirs: dirs, files: files, relative: relative }
  elsif path.file? && path.extname.downcase.match?(/\.md|\.markdown/)
    content = MARKDOWN.render(path.read)
    erb :file, locals: { content: content, filename: path.basename.to_s, relative: relative }
  else
    halt 404, "Not a markdown file"
  end
end

__END__

@@layout
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Markdown Viewer</title>
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    body {
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Helvetica, Arial, sans-serif;
      line-height: 1.6;
      color: #24292e;
      background: #f6f8fa;
    }
    .header {
      background: #24292e;
      color: #fff;
      padding: 12px 24px;
      font-size: 18px;
      font-weight: 600;
      display: flex;
      justify-content: space-between;
      align-items: center;
    }
    .width-toggle {
      background: none;
      border: 1px solid #6a737d;
      color: #fff;
      padding: 4px 12px;
      border-radius: 4px;
      cursor: pointer;
      font-size: 13px;
    }
    .width-toggle:hover { border-color: #fff; }
    .breadcrumbs {
      padding: 12px 24px;
      background: #fff;
      border-bottom: 1px solid #e1e4e8;
      font-size: 14px;
    }
    .breadcrumbs a { color: #0366d6; text-decoration: none; }
    .breadcrumbs a:hover { text-decoration: underline; }
    .container {
      max-width: 960px;
      margin: 24px auto;
      padding: 0 24px;
      transition: max-width 0.2s ease;
    }
    body.wide .container {
      max-width: none;
    }
    .file-list {
      background: #fff;
      border: 1px solid #e1e4e8;
      border-radius: 6px;
      overflow: hidden;
    }
    .file-list a {
      display: block;
      padding: 10px 16px;
      color: #0366d6;
      text-decoration: none;
      border-bottom: 1px solid #e1e4e8;
    }
    .file-list a:last-child { border-bottom: none; }
    .file-list a:hover { background: #f6f8fa; }
    .file-list .icon { margin-right: 8px; }
    .markdown-body {
      background: #fff;
      border: 1px solid #e1e4e8;
      border-radius: 6px;
      padding: 32px;
    }
    .markdown-body h1, .markdown-body h2, .markdown-body h3,
    .markdown-body h4, .markdown-body h5, .markdown-body h6 {
      margin-top: 24px;
      margin-bottom: 16px;
      font-weight: 600;
      line-height: 1.25;
    }
    .markdown-body h1 { font-size: 2em; padding-bottom: 0.3em; border-bottom: 1px solid #eaecef; }
    .markdown-body h2 { font-size: 1.5em; padding-bottom: 0.3em; border-bottom: 1px solid #eaecef; }
    .markdown-body h3 { font-size: 1.25em; }
    .markdown-body p { margin-bottom: 16px; }
    .markdown-body a { color: #0366d6; text-decoration: none; }
    .markdown-body a:hover { text-decoration: underline; }
    .markdown-body code {
      background: #f6f8fa;
      padding: 0.2em 0.4em;
      border-radius: 3px;
      font-size: 85%;
    }
    .markdown-body pre {
      background: #f6f8fa;
      padding: 16px;
      border-radius: 6px;
      overflow-x: auto;
      margin-bottom: 16px;
    }
    .markdown-body pre code { background: none; padding: 0; }
    .markdown-body blockquote {
      padding: 0 16px;
      color: #6a737d;
      border-left: 4px solid #dfe2e5;
      margin-bottom: 16px;
    }
    .markdown-body ul, .markdown-body ol { padding-left: 2em; margin-bottom: 16px; }
    .markdown-body li { margin-bottom: 4px; }
    .markdown-body table {
      border-collapse: collapse;
      width: 100%;
      margin-bottom: 16px;
    }
    .markdown-body th, .markdown-body td {
      border: 1px solid #dfe2e5;
      padding: 6px 13px;
    }
    .markdown-body th { background: #f6f8fa; font-weight: 600; }
    .markdown-body img { max-width: 100%; }
    .markdown-body hr {
      border: none;
      border-top: 1px solid #e1e4e8;
      margin: 24px 0;
    }
    .empty { padding: 24px; color: #6a737d; text-align: center; }
  </style>
</head>
<body>
  <div class="header">
    <span>Markdown Viewer</span>
    <button class="width-toggle" onclick="toggleWidth()" id="widthBtn"></button>
  </div>
  <%= yield %>
  <script>
    function applyWidth(wide) {
      document.body.classList.toggle('wide', wide);
      document.getElementById('widthBtn').textContent = wide ? 'Narrow' : 'Wide';
    }
    function toggleWidth() {
      var wide = !document.body.classList.contains('wide');
      localStorage.setItem('wideMode', wide);
      applyWidth(wide);
    }
    applyWidth(localStorage.getItem('wideMode') === 'true');
  </script>
</body>
</html>

@@directory
<div class="breadcrumbs"><%= breadcrumbs(relative) %></div>
<div class="container">
  <% if dirs.empty? && files.empty? %>
    <div class="file-list"><div class="empty">No markdown files or subdirectories found.</div></div>
  <% else %>
    <div class="file-list">
      <% dirs.each do |d| %>
        <a href="/browse/<%= d[:path] %>"><span class="icon">&#128193;</span> <%= d[:name] %>/</a>
      <% end %>
      <% files.each do |f| %>
        <a href="/browse/<%= f[:path] %>"><span class="icon">&#128196;</span> <%= f[:name] %></a>
      <% end %>
    </div>
  <% end %>
</div>

@@file
<div class="breadcrumbs"><%= breadcrumbs(relative) %></div>
<div class="container">
  <div class="markdown-body">
    <%= content %>
  </div>
</div>
