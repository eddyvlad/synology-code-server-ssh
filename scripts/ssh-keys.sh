#!/usr/bin/env sh
set -eu

DOCKER_BIN=${DOCKER_BIN:-docker}
CONTAINER_NAME=${CONTAINER_NAME:-code-server}
SSH_USER=${SSH_USER:-abc}
SSH_GROUP=${SSH_GROUP:-users}

usage() {
  cat <<'USAGE'
Usage:
  scripts/ssh-keys.sh list
  scripts/ssh-keys.sh add --file PATH
  scripts/ssh-keys.sh set --file PATH

Examples:
  scripts/ssh-keys.sh list
  scripts/ssh-keys.sh add --file ~/.ssh/id_ed25519.pub
  scripts/ssh-keys.sh set --file ~/.ssh/id_ed25519.pub
USAGE
}

require_container() {
  "$DOCKER_BIN" inspect "$CONTAINER_NAME" >/dev/null 2>&1 || {
    echo "Container not found: $CONTAINER_NAME" >&2
    exit 1
  }
}

fix_perms() {
  "$DOCKER_BIN" exec -i "$CONTAINER_NAME" sh -lc \
    "chmod 700 /config/.ssh && chmod 600 /config/.ssh/authorized_keys && chown -R ${SSH_USER}:${SSH_GROUP} /config/.ssh" \
    >/dev/null 2>&1 || true
}

cmd=${1:-}
shift || true

case "$cmd" in
  list)
    require_container
    "$DOCKER_BIN" exec -it "$CONTAINER_NAME" sh -lc 'cat /config/.ssh/authorized_keys || true'
    ;;
  add|set)
    file=""
    while [ $# -gt 0 ]; do
      case "$1" in
        -f|--file)
          file=${2:-}
          shift 2
          ;;
        -h|--help)
          usage
          exit 0
          ;;
        *)
          echo "Unknown option: $1" >&2
          usage
          exit 2
          ;;
      esac
    done

    [ -n "$file" ] || { echo "--file is required" >&2; exit 2; }
    [ -f "$file" ] || { echo "File not found: $file" >&2; exit 2; }

    require_container

    if [ "$cmd" = "set" ]; then
      cat "$file" | "$DOCKER_BIN" exec -i "$CONTAINER_NAME" sh -lc 'cat > /config/.ssh/authorized_keys'
    else
      cat "$file" | "$DOCKER_BIN" exec -i "$CONTAINER_NAME" sh -lc 'cat >> /config/.ssh/authorized_keys'
    fi

    fix_perms
    ;;
  -h|--help|help|"")
    usage
    ;;
  *)
    echo "Unknown command: $cmd" >&2
    usage
    exit 2
    ;;
esac
