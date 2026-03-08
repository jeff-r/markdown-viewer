mdv() {
  local dir="${1:-.}"
  local port="${2:-4567}"
  dir="${dir:a}"
  (cd ~/projects/ruby/markdown-viewer && bundle exec ruby app.rb "$dir" "$port")
}

compdef '_files -/' mdv
