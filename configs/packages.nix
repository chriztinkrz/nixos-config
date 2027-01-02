{ config, pkgs, inputs, ... }:
{
  # allow packages
  nixpkgs.config = {
    allowUnfree = true;
    android_sdk.accept_license = true;
  };

  # user packages which have programs option
  programs.gpu-screen-recorder.enable = true;
  # programs.dux-shell.enable = true;
  programs.zoxide = {
    enable = true;
    enableFishIntegration = true;
    flags = [ "--cmd cd" ];
  };
  programs.foot.enable = true;
  programs.mango.enable = true;
  programs.umbriel.enable = true;
  programs.hyprland= {
    enable = true;
    /* package = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;
    portalPackage = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.--desktop-portal-hyprland; */
  };
  # programs.niri.enable = true;
  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
  };
  programs.hyprlock.enable = true;
  # programs.steam.enable = true;
  programs.nix-index-database.comma.enable = true;
  services.qbittorrent.enable = true; # small exception 👍🏻
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      vulkan-loader
      libvdpau
      libva
      libxmu
      libGL
      libGLU
      libx11
      libxext
      libxrandr
      libxinerama
      libxcursor
      libxi
      glib
      zlib
      alsa-lib
      (pkgs.runCommand "steamrun-lib" {} "mkdir $out; ln -s ${pkgs.steam-run.fhsenv}/usr/lib64 $out/lib")
    ];
  };

  # plotter things
  # services.udev.packages = with pkgs; [ arduino-ide ugs ];

  # fonts
  fonts.fontconfig.enable = true;
  fonts.packages = with pkgs; [
    inter
    hermit
    noto-fonts
    noto-fonts-cjk-sans
    nerd-fonts.symbols-only
    fira-code
    fira-code-symbols
    noto-fonts-color-emoji
    redhat-official-fonts
    adwaita-fonts
    dejavu_fonts
    liberation_ttf
    courier-prime

    # zalando sans
    (pkgs.runCommand "zalando-sans" { } ''
      mkdir -p $out/share/fonts/opentype
      cp -v ${../home-manager/zalando-sans}/*.otf $out/share/fonts/opentype/
    '')
  ];

  /* font install template ig
  (pkgs.runCommand "" {
    nativeBuildInputs = [ pkgs.unzip ]; } ''
    mkdir -p $out/share/fonts/truetype
    unzip -d $out/share/fonts/truetype ${pkgs.fetchurl {
      url = "";
      sha256 = "";
    }}

  '') */
  # packages
  environment.systemPackages = with pkgs; [

  # svg2gcode
  /* (rustPlatform.buildRustPackage rec {
      pname = "svg2gcode-cli";
      version = "0.0.18";
      src = pkgs.fetchurl {
        name = "${pname}-${version}.tar.gz";
        url = "https://crates.io/api/v1/crates/${pname}/${version}/download";
        hash = "sha256-8MKaWeJzu1cFl8H/PQbJU+EWntbFqJtq+/exSFnezso=";
      };
      cargoHash = "sha256-txGRVby8MUzycgYY8OYXU6OIt9PBUDyFFHPWysp0KCI=";
      nativeBuildInputs = [ pkg-config ];
      buildInputs = [ openssl ];
  }) */

  # rofi-power
  (pkgs.writeShellScriptBin "rofi-power" ''
    ${pkgs.rofi}/bin/rofi -show power -modi "power:${pkgs.bash}/bin/bash /home/chriz/.config/rofi/scripts/rofi-power-menu" -theme-str 'window { width: 11%; }'
  '')

  # rofi external modes
  ( rofi.override {
      plugins = [
         rofi-emoji
         rofi-calc
      ];
    }
  )

  # create an fhs environment using the command `fhs`, enabling the execution of non-nixos packages in nixos
  (let base = pkgs.appimageTools.defaultFhsEnvArgs; in
    pkgs.buildFHSEnv (base // {
    name = "fhs";
    targetPkgs = pkgs:
      # pkgs.buildFHSEnv provides only a minimal FHS environment lacking many basic packages needed by most software.
      # pkgs.appimageTools provides basic packages required by most software.
      (base.targetPkgs pkgs) ++ (with pkgs; [
        pkg-config
        ncurses
        # add more if needed
      ]
    );
    profile = "export FHS=1";
    runScript = "bash";
    extraOutputsToInstall = ["dev"];
  }))

  # ns - package search
  (pkgs.writeShellApplication {
    name = "ns"; # command name
    runtimeInputs = with pkgs; [
      nix-search-tv
    ];
    # reads existing script from nix-search-tv package
    text = builtins.readFile "${pkgs.nix-search-tv.src}/nixpkgs.sh";
  })

  (pkgs.writeShellScriptBin "hypr-screenshot" ''
    MODE=$1
    DIR=~/Pictures/Screenshots
    FILE="$DIR/$(date +'%d.%m.%Y %I:%M:%S %p').png"
    mkdir -p "$DIR"

    case "$MODE" in
      output)
        ${pkgs.grim}/bin/grim -o eDP-1 -s 0.83 "$FILE"
        ;;
      region)
        ${pkgs.wayfreeze}/bin/wayfreeze &
        FREEZE_PID=$!
        sleep 0.1
        GEOM=$(${pkgs.slurp}/bin/slurp)
        sleep 0.1
        ${pkgs.grim}/bin/grim -s 0.83 -g "$GEOM" "$FILE"
        kill $FREEZE_PID
        ;;
      window)
        GEOM=$(${pkgs.hyprland}/bin/hyprctl activewindow -j | ${pkgs.jq}/bin/jq -r '"\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"')
        ${pkgs.grim}/bin/grim -s 0.83 -g "$GEOM" "$FILE"
        ;;
    esac

    if [ -f "$FILE" ]; then
      ${pkgs.wl-clipboard}/bin/wl-copy < "$FILE"
      ${pkgs.libnotify}/bin/notify-send "Screenshot" "$MODE captured & copied to clipboard" -i "$FILE"
    fi
    '')

  # normal packages
  xdg-desktop-portal-gnome
  xdg-desktop-portal-gtk

  (pkgs.symlinkJoin {
      name = "nautilus-blurred";
      paths = [ pkgs.nautilus ];
      buildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/nautilus \
          --set GDK_WAYLAND_DISABLE ext_background_effect_manager_v1
      '';
    })

  awww
  playerctl
  ffmpegthumbnailer
  bluez
  adw-gtk3
  adwaita-qt
  adwaita-qt6
  adwaita-icon-theme
  gnome-themes-extra
  libadwaita
  loupe
  brightnessctl
  tty-clock
  imagemagick
  ghostscript # for pdf conversion with imagemagick
  mpv
  gammastep
  killall
  gpu-screen-recorder
  yt-dlp
  libnotify
  comixcursors.Opaque_Black
  hellwal
  avizo
  btop
  cava
  fastfetch
  mako
  jq
  pavucontrol
  zed-editor
  nixd
  nixpkgs-fmt
  tree
  grim
  slurp
  quickshell
  qt6.qt5compat
  qt6.qtwayland
  fzf
  wayfreeze
  unimatrix
  libreoffice
  socat
  vicinae
  wlogout
  pulseaudio
  cliphist
  qbittorrent
  wl-clipboard
  onlyoffice-desktopeditors
  ffmpeg
  upower
  easyeffects
  wl-kbptr
  wlrctl
  /* heroic

    (lib.hiPrio (pkgs.runCommand "patched-heroic-desktop" {} ''
      mkdir -p $out/share/applications
      sed 's|^Exec=.*|Exec=heroic --enable-features=UseOzonePlatform --ozone-platform=x11|' \
        ${pkgs.heroic}/share/applications/com.heroicgameslauncher.hgl.desktop \
        > $out/share/application
        Reason: 1 dependency failed.
        Output paths:s/com.heroicgameslauncher.hgl.desktop
        '')) */

  powertop
  acpi

  (  (pkgs.symlinkJoin {
    name = "kdenlive-scaled";
    paths = [
      pkgs.kdePackages.kdenlive
      pkgs.kdePackages.plasma-integration
    ];
    buildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/kdenlive \
        --set QT_SCALE_FACTOR 1.2 \
        --set QT_QPA_PLATFORMTHEME kde \
        --prefix QT_PLUGIN_PATH : "${pkgs.kdePackages.plasma-integration}/${pkgs.kdePackages.qtbase.qtPluginPrefix}" \
        --prefix LD_LIBRARY_PATH : "${pkgs.lib.makeLibraryPath [
          pkgs.stdenv.cc.cc.lib
          pkgs.zlib
          pkgs.glib
          pkgs.libGL
          pkgs.libxkbcommon
          pkgs.fontconfig
          pkgs.freetype
        ]}"
    '';
  }))

  ytm-player
  inputs.nixcraft.packages.${pkgs.stdenv.hostPlatform.system}.filmcraft
  (python3.withPackages (ps: with ps; [
      pip
      virtualenv
    ]))
  android-studio
  watson
  hyprmag
  swayosd
  waybar
  kitty
  ventoy-full

  ]++ (import ./legacy_launcher/legacy_launcher.nix { inherit pkgs; });
}
