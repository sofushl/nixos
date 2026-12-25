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
        haiku = "claude --model haiku --effort low";
        sonnet = "claude --model sonnet --effort medium";
        opus = "claude --model opus --effort medium";
      };

      programs.claude-code = {
        enable = true;
        package = pkgs.claude-code;
        enableMcpIntegration = true;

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
          outputStyle = "learning";

          showTurnDuration = true;
          showMessageTimestamps = true;
          spinnerTipsEnabled = true;
          todoFeatureEnabled = true;
          terminalTitleFromRename = true;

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
          attribution = false;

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

        rules = {
          "nix" = ''
            - Host config: ${userconf.path} (flake-parts; `modules/`, `dotfiles/`). One module per file, related options grouped.
            - Prefer `nix eval` or the nixos MCP server over guessing option names and package attributes.
          '';
          "communication" = ''
            - Write in ASD-STE100 (Simplified Technical English): short, unambiguous, quantified statements. Separate observation from inference; flag uncertainty.
            - Explain what you did, why over the alternatives, and what was verified versus assumed.
            - Size output to the task. Keep the user informed of progress. Use few code comments; prefer well-structured responses.
          '';
          "permissions" = ''
            0rwx.com framework: Each project states its label (`AI:0`, `AI:R`, `AI:W`, `AI:X`) in its README or another markdown file. No label means `AI:R`.

            - **AI:0** (search and tutoring only): do not generate code, edit files, commit or open PRs.
            - **AI:R** (read the repository): read the whole repo; reviews, pointers and small snippets allowed. No edits, commits or PRs. Never approve or review others' work, and never assign tasks to others.
            - **AI:W** (AI edits, user reviews every line): editing allowed. Commit only when asked. Never push or open PRs. Ask the user before each design decision.
            - **AI:X** (AI does everything): full autonomy within the project's rules. Editing allowed. Commit, push and open PRs only when asked. Never commit or push to `main` unless explicitly asked.

            For AI:R and AI:W: never run the development workflow end to end; propose steps for the user to run. For AI:R, AI:W and AI:X: flag customer-facing code for human review.
          '';
        };
      };
    };
}
