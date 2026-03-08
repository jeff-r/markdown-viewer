# Markdown Viewer

A lightweight Sinatra web app for browsing and viewing markdown files in your browser. Point it at any directory and it renders `.md` and `.markdown` files with GitHub-style formatting.

## Requirements

- Ruby
- Bundler

## Setup

```sh
cd ~/projects/ruby/markdown-viewer
bundle install
```

## Usage

```sh
bundle exec ruby app.rb <directory> [port]
```

- `directory` — path to the folder containing your markdown files (defaults to `.`)
- `port` — port to listen on (defaults to `4567`)

Then open `http://localhost:4567` in your browser.

### Running multiple instances

Specify different ports to serve multiple directories at once:

```sh
bundle exec ruby app.rb ~/docs 4567
bundle exec ruby app.rb ~/notes 5000
```

## Shell shortcut (zsh)

A zsh plugin is included for quick access. Add this to your `~/.zshrc`:

```zsh
[[ -f ~/projects/ruby/markdown-viewer/mdv.plugin.zsh ]] && source ~/projects/ruby/markdown-viewer/mdv.plugin.zsh
```

Then reload your shell and use:

```sh
mdv ~/docs          # serve on default port 4567
mdv ~/docs 5000     # serve on port 5000
mdv .               # serve current directory
mdv                 # same as above
```

Tab completion for directory paths is included.

## Features

- **Directory browsing** — navigate folders and select markdown files
- **Markdown rendering** — tables, fenced code blocks, footnotes, strikethrough, and more via Redcarpet
- **Wide/narrow toggle** — button in the header to switch between constrained and full-width layout (remembered across pages via localStorage)
- **Breadcrumb navigation** — clickable path for easy navigation back up the tree
- **Path traversal protection** — prevents accessing files outside the specified directory
