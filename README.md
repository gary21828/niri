# NirOS — Modular Niri NixOS Configuration

A modular, declarative NixOS + Home Manager configuration built around the [Niri](https://github.com/YaLTeR/niri) scrollable tiling Wayland compositor and the [Noctalia](https://github.com/noctalia-dev/noctalia) shell.

This flake provides a clean, maintainable desktop environment tailored for daily use, with program configurations split into focused modules under `programs/`.

## Features

- **Niri** as the primary compositor (scrollable tiling, modern KDL config)
- **Noctalia** shell for a polished status bar / control center
- **Home Manager** integrated as a NixOS module
- Modular program configs:
  - Alacritty, Starship, Neovim, Git, GTK/Qt theming, Fastfetch, shell aliases, development tools
- PipeWire audio, NetworkManager, Bluetooth, printing (CUPS + Avahi), zram swap
- tuigreet login manager launching `niri-session`
- Hardware support for Intel graphics (adjustable)

## Structure

```
.
├── flake.nix                  # Flake entry point
├── flake.lock
├── configuration.nix          # System configuration
├── hardware-configuration.nix # Hardware (generated)
├── home.nix                   # Home Manager entry
└── programs/                  # Modular user program configs
    ├── niri.nix
    ├── noctalia.nix
    ├── packages.nix
    ├── alacritty.nix
    ├── starship.nix
    ├── neovim.nix
    ├── git.nix
    ├── gtk.nix
    ├── qt.nix
    ├── shell.nix
    ├── fastfetch.nix
    └── development.nix
```

## Usage

1. Clone this repository:

   ```bash
   git clone git@github.com:gary21828/niri.git ~/nixos
   ```

   (Adjust the path to match `flakeDir` in `flake.nix` if needed — currently `/home/gary/nixos`.)

2. Review and adjust:
   - Hostname / username in `flake.nix`
   - Hardware-specific settings in `configuration.nix` and `hardware-configuration.nix`
   - Timezone, locale, graphics packages, etc.

3. Build and switch:

   ```bash
   sudo nixos-rebuild switch --flake ~/nixos#nixos
   ```

   Or use the `nh` / rebuild aliases if configured in the shell module.

## Customization

- Add new program modules under `programs/` and import them in `home.nix`.
- Niri keybindings, layout, and appearance live in `programs/niri.nix`.
- Noctalia settings are in `programs/noctalia.nix`.

## Notes

- `home.stateVersion` is set to `"26.05"`.
- The flake follows `nixos-unstable` and Home Manager `master`.
- Username defaults to `gary`; hostname to `nixos`.

## License

Personal configuration — feel free to adapt for your own use.
