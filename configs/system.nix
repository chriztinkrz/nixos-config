{ config, pkgs, inputs, ... }:

{

  # kernel
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # boot thingies
  boot.loader = {
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = true;
  };

  # required for boot entry label ig?
  system.nixos.label = let
  label = builtins.getEnv "NIXOS_LABEL";
  in if label != "" then label else "unlabeled";

  # no usb autosuspend
  boot.kernelParams = [ "usbcore.autosuspend=-1" ];

  # mac-style-plymouth
  /* boot = {
    plymouth = {
      enable = true;
      themePackages = with pkgs; [ mac-style-plymouth ];
      theme = "mac-style";
    };
    kernelParams = [
      "quiet"
      "splash"
      "boot.shell_on_fail"
      "loglevel=3"
      "rd.systemd.show_status=false"
      "rd.udev.log_level=3"
      "udev.log_priority=3"
    ];
    consoleLogLevel = 0;
  }; */

  # nixos wiki plymouth
  /* boot = {
    plymouth = {
      enable = true;
      theme = "lone";
      themePackages = [
        (pkgs.adi1090x-plymouth-themes.override {
          selected_themes = [ "lone" ];
        })
      ];
    };
    kernelParams = [
      "quiet"
      "splash"
      "boot.shell_on_fail"
      "loglevel=3"
      "rd.systemd.show_status=false"
      "rd.udev.log_level=3"
      "udev.log_priority=3"
    ];
    consoleLogLevel = 0;
  }; */

  # mikuPlymouth
  /* boot = {
      plymouth = {
        enable = true;
        themePackages = [ pkgs.mikuPlymouth ];
        theme = "MikuPlymouth";
      };
      kernelParams = [
        "quiet"
        "splash"
        "boot.shell_on_fail"
        "loglevel=3"
        "rd.systemd.show_status=false"
        "rd.udev.log_level=3"
        "udev.log_priority=3"
      ];
      consoleLogLevel = 0;
    }; */

  # garbage collection and nh
  programs.nh = {
    enable = true;
    flake = "/home/chriz/nixos-config";
    clean = {
      enable = true;
      extraArgs = "--keep 100";
      dates = "hourly";
    };
  };
  nix.settings.auto-optimise-store = true;

  # disable suspend on lid close
  services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked = "ignore";
  };

  # speed up shut down things
  systemd.settings.Manager = {
    DefaultTimeoutStopSec = "10s";
  };
  services.logind.settings.Login = {
    KillUserProcesses = true;
  };

  networking.hostName = "nixosbtw";
  networking.networkmanager.enable = true;

  # set your time zone.
  time.timeZone = "Asia/Muscat";

  # internationalisation properties
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # flakes
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # configure keymap in x11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  /* flatpak
  services.flatpak = {
    enable = true;
    packages = [
      "ch.tlaun.TL"
    ];
    update.auto.enable = true;
    update.auto.onCalendar = "daily";
    uninstallUnmanaged = true;
    }; */

  # appimage
  /*programs.appimage.enable = true;
  programs.appimage.binfmt = true;
  programs.appimage.package = pkgs.appimage-run.override
  {
    extraPkgs = pkgs:
    [
      pkgs.icu
      pkgs.libxcrypt-legacy
      pkgs.python312
      pkgs.python312Packages.torch
    ];
  }; */

  # system stuff
  nix.settings = {
    extra-substituters = [ "https://noctalia.cachix.org" ];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };
  /* environment.etc."hypr/plugins.conf".text = ''
    plugin = ${pkgs.hyprlandPlugins.hy3}/lib/libhy3.so
  ''; # hy3 */
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  services.printing = {
    enable = true;
    drivers = [ pkgs.canon-cups-ufr2 ];
    extraConf = ''
      DefaultOption PrintQuality High
      DefaultOption Resolution 600dpi
    '';
  };
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        ControllerMode = "bredr";
        Experimental = true;
      };
    };
  };
  security.pam.services.hyprlock.enableGnomeKeyring = true;
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.extraConfig = {
      "99-disable-suspend" = {
        "monitor.alsa.rules" = [
          {
            matches = [
              { "node.name" = "~alsa_input.*"; }
              { "node.name" = "~alsa_output.*"; }
            ];
            actions = {
              update-props = {
                "session.suspend-timeout-seconds" = 0;
              };
            };
          }
        ];
      };
    };
  };
  services.gvfs.enable = true;
  services.udisks2.enable = true;
  services.devmon.enable = true;
  security.polkit.enable = true;
  xdg.portal = {
    enable = true;
    wlr.enable = true;
  };
  /* services.xserver = {
    enable = true;
    desktopManager = {
      xterm.enable = false;
      xfce.enable = true;
    };
    }; */
  programs.xwayland.enable = true;
  services.blueman.enable = true;
  programs.dconf.enable = true;
  services.avahi.enable = true;
  services.avahi.nssmdns4 = true;

  environment.sessionVariables.NIXOS_OZONE_WL = "1";
  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      complete -c z -w cd

      function nixswitch
        set label ""
        set host "nixosbtw"

        set i 1
        while test $i -le (count $argv)
          switch $argv[$i]
            case "-c"
              set host "common"
            case "-e"
              set host "nixosbtw"
            case "-v"
              set host "vostro"
            case "-t"
              set host "3018tu"
            case "*"
              set label $argv[$i]
          end
          set i (math $i + 1)
        end

        set dt (date "+%I:%M%p")
        if test -z "$label"
          set full_label "$dt"
        else
          set safe_label (string replace -a -r -- '[^a-zA-Z0-9:_.-]' '_' $label)
          set full_label "$dt"_"$safe_label"
        end

        cd ~/nixos-config
        git add -A
        NIXOS_LABEL="$full_label" sudo --preserve-env=NIXOS_LABEL nixos-rebuild switch --flake .#$host --impure
      end

      function nixtest
        set label ""
        set host "nixosbtw"

        set i 1
        while test $i -le (count $argv)
          switch $argv[$i]
            case "-c"
              set host "common"
            case "-e"
              set host "nixosbtw"
            case "-v"
              set host "vostro"
            case "-t"
              set host "3018tu"
            case "*"
              set label $argv[$i]
          end
          set i (math $i + 1)
        end

        set dt (date "+%I:%M%p")
        if test -z "$label"
          set full_label "$dt"
        else
          set safe_label (string replace -a -r -- '[^a-zA-Z0-9:_.-]' '_' $label)
          set full_label "$dt"_"$safe_label"
        end

        cd ~/nixos-config
        git add -A
        NIXOS_LABEL="$full_label" sudo --preserve-env=NIXOS_LABEL nixos-rebuild test --flake .#$host --impure
      end
    '';
  };

  # user account
  users.users.chriz = {
    isNormalUser = true;
    description = "chriz";
    extraGroups = [
    "networkmanager"
    "wheel"
    "uucp"
    "lock"
    "dialout"
    ];
    shell = pkgs.fish;
  };

  nixpkgs.config.permittedInsecurePackages = [
    "ventoy-1.1.18"
  ];

  # no need to change this ig
  system.stateVersion = "25.11";

}
