{ ... }:

{
  # Determinate already manages the Nix deamon, so nix-darwin shouldn't.
  nix.enable = false;

  nixpkgs.config.allowUnfree = true;
  nixpkgs.hostPlatform = "aarch64-darwin";

  system.primaryUser = "lucascodev";
  users.users.macuser = {
    home = "/Users/lucascodev";
  };
  system.stateVersion = 6;
  system.defaults = {
    NSGlobalDomain = {
      AppleInterfaceStyle = "Dark";
      KeyRepeat = 2;          # fast key repeat
      InitialKeyRepeat = 15;  # short delay before repeat
      _HIHideMenuBar = true;  # auto-hide macOS menu bar so OmniWM bar sits at the top
      AppleShowAllExtensions = true;
    };
    dock.autohide = true;
    finder.FXPreferredViewStyle = "Nlsv";  # list view by default
    finder.CreateDesktop = false;          # clean desktop
    spaces.spans-displays = false;         # separate Spaces per display (required by OmniWM)
    trackpad.Clicking = true;              # tap to click
  };
  nix-homebrew = {
    enable = true;
    user = "lucascodev";
    autoMigrate = true;
  };
  homebrew = {
    enable = true;
    onActivation.cleanup = "zap";  # remove anything not listed here
    onActivation.autoUpdate = true;
    onActivation.extraFlags = [ "--force" ];
    taps = [ "isaias-alt/tap" ];  # vexillum's tap (repo isaias-alt/homebrew-tap)
    brews = [
      "isaias-alt/tap/vexillum"
      "gentleman-programming/tap/gentle-ai"
      "gentleman-programming/tap/engram"
      "herdr"
      "bash"
      "typst"
      "colima"
      "docker"
      "docker-buildx"
      "docker-compose"
      "fnm"
      "gh"
      "git"
      "goreleaser"
      "imagemagick"
      "node"
      "opencode"
      "pnpm"
      "pngpaste"
      "postgresql@14"
      "powerlevel10k"
      "pure"
      "shfmt"
      "tree-sitter-cli"
      "trivy"
      "zoxide"
      "zsh-autosuggestions"
      "zsh-syntax-highlighting"
      "unar"
    ];
    casks = [
      "wezterm"
      "claude-code"
      "font-meslo-lg-nerd-font"
      "opensuperwhisper"
      "postman"
      "temurin@21"
      "visual-studio-code"
      "vorssaint"
      "warp"
      "antigravity-cli"
      "vercel"
      "omniwm"
    ];
  };
}
