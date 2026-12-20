_: {
  flake.nixOSModules.tiramisu = {
    pkgs,
    config,
    defaults,
    ...
  }: let
    inherit (defaults) user;
  in {
    system.stateVersion = defaults.system.nixosVersion;

    # Nix settings (read by Determinate Nixd from /etc/nix/nix.custom.conf)
    nix.settings =
      defaults.nixSettings
      // {
        trusted-users = ["root" user];
      };

    # Networking
    networking = {
      hostName = "tiramisu";
      networkmanager.enable = true;
      nameservers = [
        "192.168.0.85"
        "9.9.9.9"
        "1.1.1.1"
      ];
    };

    time.timeZone = defaults.system.timeZone;
    i18n.defaultLocale = defaults.system.locale;

    boot = {
      # Quiet boot; plymouth already adds "splash" and "loglevel=4"
      kernelParams = [
        "quiet"
        # Lockup/NMI watchdogs only cost a periodic timer and log noise
        "nowatchdog"
      ];
      # linux-zen already carries the desktop/gaming tuning (HZ=1000, full
      # preempt, ZEN_INTERACTIVE, NTSYNC/FUTEX_PI for Proton)
      # kernelPackages = pkgs.linuxPackages_zen;
      kernelPackages = pkgs.linuxPackages_cachyos;
      kernel.sysctl = {
        # A few Steam/Proton titles need a map count above the default cap
        "vm.max_map_count" = 2147483642;
      };
      loader = {
        limine = {
          enable = true;
          maxGenerations = 4;
          extraConfig = ''
            term_palette: 1e1e2e;f38ba8;a6e3a1;f9e2af;89b4fa;f5c2e7;94e2d5;cdd6f4
            term_palette_bright: 585b70;f38ba8;a6e3a1;f9e2af;89b4fa;f5c2e7;94e2d5;cdd6f4
            term_background: 1e1e2e
            term_foreground: cdd6f4
            term_background_bright: 585b70
            term_foreground_bright: cdd6f4
            interface_branding_color: 89b4fa
            interface_help_color: 89b4fa
            interface_help_color_bright: 89b4fa
          '';
          style.wallpapers = [
          ];
        };
        efi.canTouchEfiVariables = true;
      };
    };

    disko.devices.disk.main = {
      type = "disk";
      device = "/dev/disk/by-id/nvme-eui.0025385111b0876e";
      content = {
        type = "gpt";
        partitions = {
          ESP = {
            size = "1G";
            type = "EF00";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
              mountOptions = ["fmask=0077" "dmask=0077"];
            };
          };
          root = {
            size = "100%";
            content = {
              type = "btrfs";
              extraArgs = ["-f"];
              subvolumes = {
                "/@" = {
                  mountpoint = "/";
                  mountOptions = ["compress=zstd" "noatime"];
                };
                "/@home" = {
                  mountpoint = "/home";
                  mountOptions = ["compress=zstd" "noatime"];
                };
                "/@nix" = {
                  mountpoint = "/nix";
                  mountOptions = ["compress=zstd" "noatime"];
                };
              };
            };
          };
        };
      };
    };

    programs.dconf.enable = true;

    # /dev/i2c-*, so ddcutil can set monitor brightness from Umbriel's keys.
    hardware.i2c.enable = true;

    services = {
      power-profiles-daemon.enable = true;

      # Secret Service provider for CEF/Electron apps (e.g. Discord Phoenix).
      # Without it apps cannot store credentials securely and show a "No working
      # keyring found" notice.
      gnome.gnome-keyring.enable = true;

      # Caps Lock becomes the hyper key (Ctrl+Alt+Super), as on macOS where
      # Karabiner turns it into ctrl-alt-cmd. Tapping it does nothing.
      keyd = {
        enable = true;
        keyboards.default = {
          ids = ["*"];
          settings = {
            main = {
              capslock = "layer(hyper)";
            };
            hyper = {
              h = "C-A-M-h";
              j = "C-A-M-j";
              k = "C-A-M-k";
              l = "C-A-M-l";
              comma = "C-A-M-comma";
              dot = "C-A-M-dot";
              space = "C-A-M-space";
              b = "C-A-M-b";
              v = "C-A-M-v";
              e = "C-A-M-e";
              f = "C-A-M-f";
              g = "C-A-M-g";
              minus = "C-A-M-minus";
              equal = "C-A-M-equal";
              "1" = "C-A-M-1";
              "2" = "C-A-M-2";
              "3" = "C-A-M-3";
              "4" = "C-A-M-4";
              "5" = "C-A-M-5";
              "6" = "C-A-M-6";
              "7" = "C-A-M-7";
              "8" = "C-A-M-8";
              n = "C-A-M-n";
            };
          };
        };
      };
      mullvad-vpn = {
        enable = false;
        gui.enable = true;
      };
      flatpak.enable = true;
      glances = {
        # Default port is 61208
        enable = true;
        openFirewall = true;
      };
      xserver.videoDrivers = ["nvidia"];

      # Audio for the desktop and Quickshell's volume indicator.
      pipewire = {
        enable = true;
        alsa.enable = true;
        alsa.support32Bit = true;
        pulse.enable = true;
      };
      upower.enable = true;
      gvfs.enable = true;

      # Replaces SDDM. Noctalia Greeter runs on greetd and offers Umbriel as
      # the session. The module enables greetd, AccountsService, and Polkit.
      displayManager.noctalia-greeter = {
        enable = true;
        settings = {
          appearance.scheme = "Catppuccin";
          keyboard.layout = "us";
          cursor.size = 24;
        };
      };
    };

    security.rtkit.enable = true;

    boot.plymouth.enable = true;

    systemd = {
      # Suspend-to-RAM used to "immediately" wake up: S3 only lasted 1-2s.
      # The Samsung 970 EVO Plus asserts PCIe PME ~2s after its root port goes
      # into D3, and this B550 board treats that as a wake event. Measured by
      # arming one wake source at a time: root port 0000:00:01.1 (ACPI GPP0)
      # reproduces it every time; the NVIDIA GPU, both xHCI controllers, the
      # NIC and USB devices all sleep fine when armed alone.
      # Nothing useful can wake a desktop through its SSD, so the port's wakeup
      # stays disabled. sleep.target is reached before systemd-suspend runs, so
      # re-asserting it there covers every suspend, not just boot.
      services.disable-nvme-rootport-wakeup = {
        description = "Disable spurious PME wakeup from the NVMe root port";
        wantedBy = ["multi-user.target" "sleep.target"];
        before = ["sleep.target"];
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${pkgs.bash}/bin/bash -c 'echo disabled > /sys/bus/pci/devices/0000:00:01.1/power/wakeup'";
        };
      };

      # Wake-on-LAN, matched by MAC
      network.links."50-wol" = {
        matchConfig.MACAddress = "74:56:3c:30:fc:b7";
        linkConfig = {
          NamePolicy = "keep kernel database onboard slot path";
          AlternativeNamesPolicy = "database onboard slot path";
          MACAddressPolicy = "persistent";
          WakeOnLan = "magic";
        };
      };

      user.services.steam = {
        enable = true;
        description = "Open Steam in the background at boot";
        wantedBy = ["graphical-session.target"];
        after = ["graphical-session.target"];
        partOf = ["graphical-session.target"];
        serviceConfig = {
          ExecStart = "${config.programs.steam.package}/bin/steam -nochatui -nofriendsui -silent";
          Restart = "on-failure";
          RestartSec = "5s";
        };
      };
    };
    hardware = {
      bluetooth.enable = true;
      graphics = {
        enable = true;
      };
      nvidia = {
        package = pkgs.nvidia_cachyos;
        modesetting.enable = true;
        nvidiaSettings = false;
        open = true;
      };
    };

    programs = {
      fish.enable = true;
      umbriel.enable = true;
      steam = {
        enable = true;
        extest.enable = true;
        protontricks.enable = true;
        extraCompatPackages = [pkgs.proton-ge-bin];
      };
      _1password.enable = true;
      _1password-gui = {
        enable = true;
        # Certain features, including CLI integration and system authentication support,
        # require enabling PolKit integration on some desktop environments (e.g. Umbriel).
        polkitPolicyOwners = [user];
      };
    };

    users.users.${user} = {
      isNormalUser = true;
      description = user;
      # Only used when the user is first created; SSH below is key-only, so
      # this can't be used to log in remotely.
      initialPassword = "changeme";
      shell = pkgs.fish;
      # Keep the user systemd manager running before login so Sunshine can
      # serve the login greeter.
      linger = true;
      extraGroups = ["wheel" "networkmanager" "video" "audio"];
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIxoqb81bUGp//jr1iYhEMSq7XhzWLtGAJJTu81heOxQ"
      ];
    };

    # Host secrets. The SSH host key doubles as the age decryption key, so
    # nothing needs to be provisioned on the machine.
    sops = {
      age.sshKeyPaths = ["/etc/ssh/ssh_host_ed25519_key"];
      # User passwords are needed before users are created, so this is
      # decrypted early, to /run/secrets-for-users/power-password.
      secrets."power-password" = {
        sopsFile = ./secrets.yaml;
        neededForUsers = true;
      };
    };

    users.users.power = {
      isNormalUser = true;
      description = "Remote power off";
      hashedPasswordFile = config.sops.secrets."power-password".path;
      shell = pkgs.fish;
      # Home Assistant sends the magic packet and shuts the machine down again.
      # The key carries a forced command, so it can do nothing but power off.
      openssh.authorizedKeys.keys = [
        ''command="systemctl poweroff",restrict ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDjO6Vb/Nz199Hu2A8uFyWYeobQJTqbLFkCeqqQisQyC homeassistant@dev.kuipr.de''
      ];
    };

    services.openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = true;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "no";
      };
      # Appended after the settings above; Match blocks must come last, and
      # the FIRST matching Match block wins, so power must come first.
      extraConfig = ''
        Match User power
          PasswordAuthentication yes
        Match all
          PasswordAuthentication no
      '';
    };

    # Remote SSH sessions have no seat, so the default polkit policy denies
    # them power-off. Allow the power user exactly that (and reboot), and
    # nobody else.
    security.polkit = {
      enable = true;
      extraConfig = ''
        polkit.addRule(function(action, subject) {
          if (subject.user == "power" &&
              (action.id == "org.freedesktop.login1.power-off" ||
               action.id == "org.freedesktop.login1.power-off-multiple-sessions" ||
               action.id == "org.freedesktop.login1.power-off-ignore-inhibit" ||
               action.id == "org.freedesktop.login1.reboot" ||
               action.id == "org.freedesktop.login1.reboot-multiple-sessions" ||
               action.id == "org.freedesktop.login1.reboot-ignore-inhibit")) {
            return polkit.Result.YES;
          }
        });
      '';
    };
    environment = {
      pathsToLink = ["/share/fish"];
      shells = [pkgs.fish];

      # XWayland apps (Steam) read the cursor theme from the environment. The
      # Umbriel's cursor setting only covers Wayland clients.
      sessionVariables = {
        XCURSOR_THEME = "breeze_cursors";
        XCURSOR_SIZE = "24";
      };

      systemPackages = with pkgs; [
        papirus-icon-theme
      ];
    };

    # The LG ULTRAWIDE is 81 PPI, so hinting and subpixel rendering matter.
    fonts.fontconfig = {
      antialias = true;
      hinting = {
        enable = true;
        style = "full";
      };
      subpixel = {
        rgba = "rgb";
        lcdfilter = "default";
      };
    };

    fonts.packages = with pkgs; [
      inter
      maple-mono.NF
      (stdenvNoCC.mkDerivation {
        pname = "lucida-console";
        version = "1.60";
        src = fetchurl {
          name = "lucon.ttf";
          url = "https://raw.githubusercontent.com/famesxd/Lucida-Console/15a149da9bde8c5290a551cde1bdb376f19d10af/lucon.ttf";
          hash = "sha256-bd9k7oltJM+ZCPEVriIKfPoY3ANLxKaOTbaNzVfHFRI=";
        };
        dontUnpack = true;
        installPhase = ''
          runHook preInstall
          mkdir -p $out/share/fonts/truetype
          cp $src $out/share/fonts/truetype/lucon.ttf
          runHook postInstall
        '';
      })
    ];

    # Home Manager
    home-manager.users.${user} = _: {
      home = {
        stateVersion = defaults.system.nixosVersion;
        username = user;
        homeDirectory = "/home/${user}";
        sessionVariables.EDITOR = "nvim";

        packages = with pkgs; [
          # Games
          beammp-launcher
          ffmpeg # compress_mov_to_mp4
          lutris-unwrapped
          prismlauncher
          unrar # game archives
          wl-clipboard
        ];
      };
      programs.home-manager.enable = true;
    };
  };
}
