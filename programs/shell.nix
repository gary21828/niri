{ flakeDir, ... }:

{
  # Shell aliases for system rebuilds and maintenance
  home.shellAliases = {
    # Update flake inputs and rebuild the system
    update = "nh os switch -u ${flakeDir}";

    # Rebuild without updating flake inputs
    rebuild = "nh os switch ${flakeDir}";

    # Remove all old generations immediately
    clean = "sudo nix-collect-garbage -d";

    # Prune old generations while keeping recent ones
    cleanup = "nh clean all --keep 3 --keep-since 7d";

    # Store optimization
    optimise = "nix store optimise";

    # Search packages (flakes mode; nix search no longer takes --channel)
    search = "nix search nixpkgs";

    # List system generations
    generations = "nixos-rebuild list-generations";
  };

  # Login shell
  programs.bash.enable = true;

  # Interactive terminal shell
  programs.fish = {
    enable = true;

    # Disable greeting and show fastfetch once per shell session tree
    interactiveShellInit = ''
      set -g fish_greeting

      if not set -q FASTFETCH_SHOWN
        set -gx FASTFETCH_SHOWN 1
        fastfetch
      end
    '';
  };
}
