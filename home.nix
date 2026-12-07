{ config, lib, pkgs, user, ... }:

let
  username = "macuser";
  homeDir = "/Users/lucascodev";
  dotfiles = "${homeDir}/.dotfiles";
in

{
  home.username = username;
  home.homeDirectory = homeDir;
  home.stateVersion = "24.11";
  home.packages = with pkgs; [
    # cli i use constantly
    ripgrep # fast search
    fd # fast find
    eza # better ls
    fzf # fuzzy finder
    jq # json on the command line
    neovim
    go # official Go toolchain
    rustup # official Rust toolchain manager
    delta # side-by-side diffs for lazygit
    lazydocker # docker TUI (talks to the colima daemon)
    # the font everything renders in
    nerd-fonts.jetbrains-mono
  ];

  fonts.fontconfig.enable = true;
  home.sessionVariables = {
    EDITOR = "nvim";
    CLAUDE_CODE_AUTO_COMPACT_WINDOW = "500000"; # compact at a fixed 500k tokens instead of Claude Code's per-model default
    CLAUDE_CODE_DISABLE_FEEDBACK_SURVEY = "1";
    PNPM_HOME = "${config.home.homeDirectory}/Library/pnpm"; # pnpm global store root
  };
  home.sessionPath = [
    "${config.home.homeDirectory}/flutter/bin"
    "${config.home.homeDirectory}/.local/bin"
    "${config.home.homeDirectory}/Library/pnpm/bin" # pnpm global bins
    "${config.home.homeDirectory}/.cargo/bin" # cargo installed binaries
  ];

  programs.zoxide.enable = true;

  programs.lazygit = {
    enable = true;
    settings = {
      gui.sidePanelWidth = 0.2; # more room for the side-by-side diff
      git.pagers = [
        { colorArg = "never"; pager = "delta --side-by-side --dark --paging=never"; }
      ];
    };
  };

  programs.zsh = {
    enable = true;
    profileExtra = ''
      eval "$(/opt/homebrew/bin/brew shellenv)"
      export PATH="/usr/local/share/dotnet:$PATH"
    '';
    autosuggestion.enable = true; # ghost text from history
    syntaxHighlighting.enable = true; # commands turn green when valid
    initContent = ''
      bindkey '^f' autosuggest-accept
      eval "$(fnm env)"
    '';
    shellAliases = {
      ".." = "cd ..";
      add = "git add .";
      push = "git push";
      status = "git status";
      pull = "git pull";
      main = "git switch main";
      develop = "git switch develop";
      cc = "claude";
      oc = "opencode";
      ls = "eza";
      ll = "eza -la";
      la = "eza -a";
      l = "eza -l";
      lt = "eza -TL 2";
      cd = "z";
    };
  };

  programs.git.settings.user = {
    name = "isaias-alt";
    email = "cascolucasisaias@gmail.com";
  };

  programs.starship = {
    enable = true;
    settings = {
      add_newline = false;
      format = "$directory$git_branch$git_status$cmd_duration$line_break$character";
      # Colors match the Solarized Osaka palette (same theme as nvim/wezterm/herdr).
      directory.style = "bold #268bd3";
      git_branch.style = "bold #d23681";
      git_status.style = "#b28500";
      character = {
        success_symbol = "[❯](bold #849900)";
        error_symbol = "[❯](bold #db302d)";
      };
      cmd_duration.format = "[$duration](#b28500) ";
    };
  };

  home.file.".config/wezterm".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/wezterm";
  home.file.".config/nvim".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/nvim";
  home.file.".config/herdr".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/herdr";
  # Per-file, not the whole dir: herdr-app owns ~/.config/herdr-app and rewrites most of it on start.
  home.file.".config/herdr-app/themes/atom-one-night-flat.json".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/herdr-app/themes/atom-one-night-flat.json";
  home.file.".config/herdr-app/themes/catppuccin-macchiato.json".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/herdr-app/themes/catppuccin-macchiato.json";
  home.file.".config/herdr-app/themes/solarized-osaka.json".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/herdr-app/themes/solarized-osaka.json";
  home.file.".config/herdr-app/themes/atom-just-black.json".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/herdr-app/themes/atom-just-black.json";
  home.file.".config/herdr-app/themes/one-dark-pro-max.json".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/herdr-app/themes/one-dark-pro-max.json";
  # opencode keeps ~/.config/opencode (opencode.json, cli.json, skills, plugins)
  # outside home-manager; only the theme file is linked in, so a rebuild never
  # has to own the rest of that directory.
  home.file.".config/opencode/themes/atom-just-black.json".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/opencode/themes/atom-just-black.json";
  # Per-file, not the whole dir: OmniWM keeps generated defaults/runtime files
  # and recovery backups inside ~/.config/omniwm and ~/.config/omniwm/shell.
  home.file.".config/omniwm/settings.toml".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/omniwm/settings.toml";
  home.file.".config/omniwm/shell/shell.toml".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/omniwm/shell/shell.toml";
  # Settings and CLAUDE.md are owned by Claude Code and gentle-ai at runtime
  # (gentle-ai rewrites them with its hooks and plugins), so home-manager must
  # not symlink them. Only the static assets stay managed here.
  home.file.".claude/skills".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.claude/skills";
  home.file.".claude/themes".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.claude/themes";
  home.file.".pi/agent/extensions".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.pi/agent/extensions";
  home.file.".pi/agent/AGENTS.md".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/AGENTS.md";

  # Propagate home/AGENTS.md into gentle-ai-managed agents using bounded marker
  # blocks (and an Antigravity always_on rule) instead of symlinks, which
  # gentle-ai refuses to rewrite.
  home.activation.syncAgentRules = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    if [ -x "${dotfiles}/sync-agents.sh" ]; then
      run env HOME="${homeDir}" PATH="${pkgs.coreutils}/bin:${pkgs.diffutils}/bin:$PATH" \
        "${pkgs.bash}/bin/bash" "${dotfiles}/sync-agents.sh"
    fi
  '';

}
