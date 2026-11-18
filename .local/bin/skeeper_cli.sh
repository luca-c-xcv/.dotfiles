#!/bin/bash


# tmux-skeeper: restore session and attach
skeeper_restore() {
  local session="${1:-}"
  if [ -z "$session" ]; then
    echo "Usage: skeeper_restore <session-name>"
    echo "Available sessions:"
    ~/.tmux/plugins/tmux-skeeper/scripts/sessions.sh list
    return 1
  fi

  ~/.tmux/plugins/tmux-skeeper/scripts/sessions.sh restore "$session" && \
    tmux attach-session -t "$session"
}
