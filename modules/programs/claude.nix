# Copyright (C) 2026 Sofus Højberg Lind
# SPDX-License-Identifier: AGPL-3.0-or-later

{
  flake.homeModules.claude =
    {
      pkgs,
      lib,
      userconf,
      ...
    }:

    # REQUIRES PRESERVATION OF "$HOME/.claude.json" "$HOME/.claude/"

    let
      inherit (import ../../lib/pkgs.nix pkgs) ponytail agentSkills;

      statusLine = pkgs.writeShellApplication {
        name = "claude-statusline";
        runtimeInputs = [
          pkgs.jq
          pkgs.git
          pkgs.coreutils
        ];
        text = ''
          payload=$(cat)
          model=$(printf '%s' "$payload" | jq -r '.model.display_name // "?"')
          dir=$(printf '%s' "$payload" | jq -r '.workspace.current_dir // .cwd // "."')
          context=$(printf '%s' "$payload" | jq -r '.context_window.used_percentage // empty')
          branch=$(git -C "$dir" rev-parse --abbrev-ref HEAD 2>/dev/null || true)

          printf '[%s] %s' "$model" "$(basename "$dir")"
          if [ -n "$branch" ]; then
            printf ' (%s)' "$branch"
          fi
          if [ -n "$context" ]; then
            printf '  %.0f%% context' "$context"
          fi
        '';
      };
    in
    {

      home.shellAliases = {
        "haiku" = "claude --model haiku --effort low";
        "sonnet" = "claude --model sonnet --effort medium";
        "opus" = "claude --model opus --effort medium";
      };

      programs.claude-code = {
        enable = true;
        package = pkgs.claude-code;
        mutableSettings = true;

        settings = {
          showThinkingSummaries = true;
          switchModelsOnFlag = true;
          theme = "dark";

          statusLine = {
            type = "command";
            command = lib.getExe statusLine;
          };

          voice = {
            enabled = true;
            mode = "hold";
          };

          editorMode = "vim";
          viewMode = "default";
          outputStyle = "learning";

          showTurnDuration = true;
          showMessageTimestamps = true;
          spinnerTipsEnabled = true;
          todoFeatureEnabled = true;
          terminalTitleFromRename = true;
          prefersReducedMotion = false;
          syntaxHighlightingDisabled = false;

          autoCompactEnabled = true;
          precomputeCompactionEnabled = true;

          cleanupPeriodDays = 30;
          fileCheckpointingEnabled = true;
          autoMemoryEnabled = true;

          env = {
            DISABLE_AUTOUPDATER = "1";
            PAGER = "cat";
          };

          respectGitignore = true;
          defaultShell = "bash";
          permissions.defaultMode = "default";
          attribution = false;

          # Never allowed, whatever else matches.
          permissions.deny = [
            "Read(**/.env)"
            "Read(**/.env.*)"
            "Read(**/secrets/**)"
            "Read(**/*.age)"
            "Read(~/.ssh/**)"
            "Read(~/.gnupg/**)"
            "Read(~/.claude/.credentials.json)"
            "Read(~/.netrc)"
            "Read(**/*.pem)"
            "Bash(rm -rf /*)"
          ];

          # Always prompt, even in permissive modes.
          permissions.ask = [
            "Bash(sudo *)"
            "Bash(nixos-rebuild *)"
            "Bash(nix-collect-garbage *)"
            "Bash(git push *)"
            "Bash(git reset --hard *)"
            "Bash(git clean *)"
            "Bash(git restore *)"
            "Bash(git * --output*)"
            "Bash(nix eval * --write-to*)"
          ];

          permissions.allow = [
            # Nix evaluation and introspection
            "Bash(nix eval *)"
            "Bash(nix-instantiate --eval *)"
            "Bash(nix search *)"
            "Bash(nix flake show *)"
            "Bash(nix flake metadata *)"
            "Bash(nix path-info *)"
            "Bash(nix why-depends *)"
            "Bash(nix derivation show *)"
            "Bash(nix store ls *)"
            "Bash(nixos-option *)"
            "Bash(nixfmt --check *)"

            # Git, read-only subcommands
            "Bash(git status *)"
            "Bash(git diff *)"
            "Bash(git log *)"
            "Bash(git show *)"
            "Bash(git blame *)"
            "Bash(git ls-files *)"
            "Bash(git rev-parse *)"
            "Bash(git describe *)"
            "Bash(git shortlog *)"
            "Bash(git show-ref *)"
            "Bash(git stash list *)"
            "Bash(git branch --list *)"
            "Bash(git tag --list *)"

            # Filesystem and host metadata
            "Bash(ls *)"
            "Bash(stat *)"
            "Bash(df *)"
            "Bash(du *)"
            "Bash(readlink *)"
            "Bash(realpath *)"
            "Bash(command -v *)"
            "Bash(which *)"
            "Bash(uname *)"
            "Bash(nproc *)"
            "Bash(lscpu *)"
            "Bash(lsblk *)"
            "Bash(free *)"
            "Bash(uptime *)"

            # Systemd unit state
            "Bash(systemctl list-units *)"
            "Bash(systemctl is-active *)"
            "Bash(systemctl is-enabled *)"

            "WebSearch"
            "mcp__plugin_hm_nixos__nix"
          ];
        };

        plugins = {
          ponytail = ponytail;
          agent-skills = agentSkills;
        };

        mcpServers.nixos = {
          type = "stdio";
          command = lib.getExe pkgs.mcp-nixos;
        };

        enableMcpIntegration = true;

        rules = {
          "nix" = ''
            - Host config: ${userconf.path} (flake-parts; `modules/`, `dotfiles/`). One module per file, related options grouped.
            - Prefer `nix eval` or the nixos MCP server over guessing option names and package attributes.
          '';
          "communication" = ''
            - Write in ASD-STE100 (Simplified Technical English): short, unambiguous, quantified statements; separate observation from inference; flag uncertainty.
            - Explain yourself: what you did, why over the alternatives, what was verified versus assumed.
            - Size output to the task. Keep output concise when the user must review or maintain it.
            - Keep the user informed of process and progress.
          '';
          "permissions" = ''
            ## AI permission levels
            Source: AI.md in sofushl/sofushl (0rwx.com framework).
            Each project states its label in its README or another markdown file: `AI:0`, `AI:R`, `AI:W` or `AI:X`.
            Find the label before acting. If no label is found, act as `AI:R`.

            ### AI:0 - AI does not touch the project
            - Search and tutoring only.
            - Do not generate code.
            - Do not edit project files.
            - Do not commit. Do not open PRs.

            ### AI:R - AI reads the repository
            - Read the whole repository.
            - Review, pointers and small snippets are allowed.
            - Explain or review business logic only when asked.
            - Do not edit project files.
            - Do not commit. Do not open PRs.
            - Never approve or review others' work. Never assign tasks to others.
            - Never run the development workflow end to end. Propose steps for the user to run.
            - Flag customer-facing code for human review.

            ### AI:W - AI edits, user reviews every line
            - Editing project files is allowed.
            - Commit only when the user asks. The user reviews every change.
            - Never push. Never open PRs. The user pushes and opens PRs.
            - Never run the development workflow end to end. Propose steps for the user to run.
            - Ask the user before each design decision.
            - Flag customer-facing code for human review.

            ### AI:X - AI does everything
            - Full autonomy within the rules stated in the project.
            - Editing project files is allowed.
            - Commit, push and open PRs only when the user asks.
            - Never commit or push to `main`, unless the user explicitly asks.
            - Flag customer-facing code for human review.
          '';

        };
      };
    };
}
