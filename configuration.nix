{ config, pkgs, hostname, username, flakeDir, ... }:

{
  # Hardware
  imports = [ ./hardware-configuration.nix ];

  # Bootloader
  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 10;
  };
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.timeout = 5;

  # Non-free redistributable firmware and Intel microcode updates.
  hardware.enableRedistributableFirmware = true;

  # Compressed RAM swap instead of disk-backed swap.
  zramSwap.enable = true;

  # Prefer swapping idle pages into zram instead of dropping caches.
  boot.kernel.sysctl."vm.swappiness" = 100;

  # Networking
  networking.hostName = hostname;
  networking.networkmanager.enable = true;

  # Time and locale
  time.timeZone = "America/Edmonton";
  i18n.defaultLocale = "en_CA.UTF-8";

  # Input method (Wayland Fcitx5 with Chinese addons)
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5 = {
      waylandFrontend = true;
      addons = [ pkgs.qt6Packages.fcitx5-chinese-addons ];
    };
  };

  # Graphics (Intel HD 4600, Haswell / Gen7.5)
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      # Haswell is too old for intel-media-driver (Gen8+) and vpl-gpu-rt
      # (Gen12+); the legacy i965 driver provides VA-API on this GPU.
      intel-vaapi-driver
      libva-utils # vainfo
    ];
  };

  # Audio
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };

  # Bluetooth (Noctalia's control center provides the UI)
  hardware.bluetooth.enable = true;

  # Power / device management
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;
  services.udisks2.enable = true;
  services.gvfs.enable = true;

  # Printing (CUPS). Avahi provides mDNS/DNS-SD so network printers are
  # discovered automatically; nssmdns4 also resolves `.local` hostnames.
  # openFirewall defaults to true, which opens UDP 5353 for mDNS.
  services.printing.enable = true;
  services.avahi = {
    enable = true;
    nssmdns4 = true;
  };

  # Desktop (niri compositor with tuigreet as the login manager)
  programs.niri.enable = true;
  services.greetd = {
    enable = true;
    useTextGreeter = true;
    settings = {
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --remember-user-session --asterisks --cmd ${config.programs.niri.package}/bin/niri-session";
      };
    };
  };

  # Primary user
  users.users.${username} = {
    isNormalUser = true;
    description = username;
    # Device access (sound, webcam, GPU, input) is granted per-session by
    # systemd-logind uaccess ACLs, so only sudo and NetworkManager control
    # are needed here.
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
  };

  # System-wide browser
  programs.firefox.enable = true;

  # Allow unfree software
  nixpkgs.config.allowUnfree = true;

  # Flake helper and scheduled store cleanup
  programs.nh = {
    enable = true;
    flake = flakeDir;
    clean = {
      enable = true;
      extraArgs = "--keep-since 7d --keep 3";
    };
  };

  # Nix settings
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];

    # Noctalia/Luciole binary cache (key from Luciole's installation docs).
    # `extra-` keeps cache.nixos.org enabled alongside it.
    extra-substituters = [ "https://noctalia.cachix.org" ];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };

  # Deduplicate the store on a daily timer instead of hashing every path while
  # it is added (auto-optimise-store slowed down every build on this machine).
  nix.optimise.automatic = true;

  # System packages (essentials; desktop apps in home-manager)
  environment.systemPackages = with pkgs; [
    # Session helpers spawned by the niri config
    xwayland-satellite
    polkit_gnome
    nautilus
    wl-clipboard
    xdg-utils
  ];

  # Base font families used by the desktop config
  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      # Noto Sans / Noto Sans Mono (used by Noctalia and GTK). enableDefaultPackages
      # provides the CJK and emoji Noto variants, but not the base package.
      noto-fonts
      # Maple Mono NF CN (used by Alacritty)
      maple-mono.NF-CN-unhinted
    ];
  };

  # Make Electron apps use Wayland natively and set the default editor.
  # nixpkgs sets EDITOR=nano via mkDefault, so this wins. Session-level
  # variables (not just bash) so GUI apps launched by niri/Nautilus see them.
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    EDITOR = "micro";
    VISUAL = "micro";
  };

  # Polkit authentication agent. Do NOT add a systemd user unit for it:
  # polkit_gnome (in environment.systemPackages) ships an XDG autostart entry,
  # and niri's xdg-desktop-autostart.target already launches it. A second
  # instance cannot register ("authentication agent already exists") and
  # leaves a failed systemd unit behind.

  # Keep at the release initially installed on this machine.
  system.stateVersion = "26.11";
}
