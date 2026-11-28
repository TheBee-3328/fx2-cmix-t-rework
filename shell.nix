
{ pkgs ? import <nixpkgs> {} }:

let
  agentSandbox = pkgs.writeShellScriptBin "agent-sandbox" ''
    set -euo pipefail

    AGENT_BIN="$(command -v cursor-agent)"

    if [ -z "$AGENT_BIN" ]; then
      echo "ERROR: cursor-agent not found"
      exit 1
    fi

    WORKSPACE="$(pwd -P)"

    if [ "$WORKSPACE" = "/" ] || [ "$WORKSPACE" = "$HOME" ]; then
      echo "Refusing to sandbox root or home directory"
      exit 1
    fi

    AGENT_HOME="''${CURSOR_AGENT_HOME:-$HOME/.local/share/cursor-agent-sandbox}"

    mkdir -p "$AGENT_HOME"
    AGENT_HOME="$(cd "$AGENT_HOME" && pwd -P)"

    echo "Cursor: $AGENT_BIN"
    echo "Workspace: $WORKSPACE"
    echo "Agent home: $AGENT_HOME"
    echo "Sandbox: Bubblewrap"

    BWRAP_ARGS=(
      --die-with-parent
      --new-session

      --unshare-user
      --unshare-pid
      --unshare-ipc
      --unshare-uts

      # Host filesystem read-only
      --ro-bind / /

      # Runtime filesystems
      --dev /dev
      --proc /proc
      --tmpfs /tmp

      # Writable workspace
      --dir /tmp/workspace
      --bind "$WORKSPACE" /tmp/workspace

      # Persistent isolated Cursor home
      --dir /tmp/agent-home
      --bind "$AGENT_HOME" /tmp/agent-home

      # Hide host user directories
      --tmpfs /home
      --tmpfs /root

      # Environment
      --setenv HOME /tmp/agent-home
      --setenv USER agent
      --setenv TMPDIR /tmp
      --setenv PATH "$PATH"
      --setenv XDG_CONFIG_HOME /tmp/agent-home/.config
      --setenv XDG_CACHE_HOME /tmp/agent-home/.cache

      --chdir /tmp/workspace
    )

    # Protect important project configuration
    for file in \
      shell.nix \
      flake.nix \
      flake.lock
    do
      if [ -f "$WORKSPACE/$file" ]; then
        echo "Protecting $file"
        BWRAP_ARGS+=(
          --ro-bind
          "$WORKSPACE/$file"
          "/tmp/workspace/$file"
        )
      fi
    done

    echo "Starting sandbox..."

    exec ${pkgs.bubblewrap}/bin/bwrap \
      "''${BWRAP_ARGS[@]}" \
      -- "$AGENT_BIN" \
      --force \
      --sandbox enabled \
      "$@"
  '';
in
pkgs.mkShell {
  packages = with pkgs; [
    cursor-cli
    bubblewrap
    tmux
    git

    rustc
    cargo
    rustfmt
    clippy
    gcc
    gnumake
    pkg-config

    agentSandbox
  ];
}
