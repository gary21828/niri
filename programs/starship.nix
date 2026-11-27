{ pkgs, ... }:

{
  # Starship prompt (plain-text symbols, no Nerd Font required)
  programs.starship = {
    enable = true;
    # Base nixpkgs is already nixos-unstable, so no separate unstable
    # package set is needed here.
    package = pkgs.starship;

    settings = {
      command_timeout = 1000;

      # Prompt layout
      format = ''
        $os$username$hostname$directory$git_branch$git_status$package$python$nodejs$rust$golang
        $character'';
      right_format = "$cmd_duration$jobs$time";

      # Operating system label
      os = {
        disabled = false;
        format = "[$symbol]($style) ";
        symbols = {
          NixOS = "NixOS";
          Linux = "Linux";
        };
      };

      # Username (shown on SSH/root by default)
      username = {
        style_user = "bold cyan";
        format = "[$user]($style)";
      };

      # Hostname (shown on SSH by default)
      hostname.format = "@[$hostname](bold yellow) ";

      # Working directory
      directory = {
        style = "bold blue";
        read_only = " (RO)";
        format = "in [$path]($style)[$read_only]($read_only_style) ";
      };

      # Git branch
      git_branch = {
        symbol = "git:";
        format = "on [$symbol$branch]($style) ";
      };

      # Git status
      git_status = {
        format = "([$all_status$ahead_behind]($style) )";
        conflicted = "conflict ";
        ahead = "ahead \${count} ";
        behind = "behind \${count} ";
        diverged = "diverged ";
        untracked = "?\${count} ";
        stashed = "stash \${count} ";
        modified = "modified \${count} ";
        staged = "staged \${count} ";
        renamed = "renamed \${count} ";
        deleted = "deleted \${count} ";
      };

      # Command duration
      cmd_duration = {
        min_time = 500;
        show_milliseconds = true;
      };

      # Current time
      time = {
        disabled = false;
        format = "at [$time](bold white)";
        time_format = "%H:%M:%S";
      };

      # Background jobs
      jobs.symbol = "jobs ";

      # Prompt character
      character = {
        success_symbol = "[>](bold green)";
        error_symbol = "[>](bold red)";
        vimcmd_symbol = "[<](bold yellow)";
      };

      # Language and package indicators
      python = {
        symbol = "Python ";
        format = "via [$symbol$version](yellow) ";
      };

      nodejs = {
        symbol = "Node ";
        format = "via [$symbol$version](green) ";
      };

      rust = {
        symbol = "Rust ";
        format = "via [$symbol$version](red) ";
      };

      golang = {
        symbol = "Go ";
        format = "via [$symbol$version](cyan) ";
      };

      package.symbol = "pkg ";
    };
  };
}
