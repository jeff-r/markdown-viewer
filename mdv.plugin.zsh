mdv() {
  local dir="${1:-.}"
  local port="${2:-4567}"
  (cd ~/projects/ruby/pdf && bundle exec ruby app.rb "$dir" "$port")
}

compdef '_files -/' mdv
