{ config, pkgs, lib, inputs, ...}: let
  system = pkgs.stdenv.hostPlatform.system;
  username = "satoshi";
  password = "satoshi";
in {
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  virtualisation.vmVariant.virtualisation = {
    cores = 6;
    memorySize = 4 * 1024;
    diskSize = 50 * 1024;
  };

  # Set the Nix registry for nixpkgs to be this pinned version.
  # This way, commands which use the registry won't use another Nixpkgs
  nix.registry.nixpkgs.flake = inputs.nixpkgs;

  # Enable Nix flakes
  nix.extraOptions = ''
    experimental-features = nix-command flakes
  '';

  time.timeZone = "Etc/UTC";

  environment.systemPackages = with pkgs; [
    alacritty
    htop
    vim
    brave
    inputs.self.packages."${system}".libbitcoin-explorer
    (symlinkJoin {
      name = "sparrow-regtest";
      paths = [
        sparrow
        (writeShellScriptBin "sparrow-regtest" ''
          exec ${lib.getExe sparrow} --network regtest "$@"
        '')
        (makeDesktopItem {
          name = "sparrow-regtest";
          desktopName = "Sparrow (Regtest)";
          exec = "sparrow-regtest";
          icon = "sparrow";
          categories = [ "Finance" ];
        })
      ];
    })
  ];

  programs.labwc.enable = true;
  
  services.displayManager.noctalia-greeter.enable = true;

  systemd.user.services.labwc-config-generator = let
    autostart = pkgs.writeText "autostart" ''
      ${lib.getExe pkgs.swaybg} -i ${pkgs.nixos-artwork.wallpapers.catppuccin-frappe}/share/backgrounds/nixos/nixos-wallpaper-catppuccin-frappe.png > /dev/null 2>&1 &
      ${lib.getExe pkgs.sfwbar} > /dev/null 2>&1 &
    '';

    script = pkgs.writeShellScript "labwc-config-generator.bash" ''
      export PATH=${lib.makeBinPath [ pkgs.coreutils pkgs.labwc pkgs.labwc-menu-generator ]}
      mkdir -p $HOME/.config/labwc
      labwc-menu-generator > $HOME/.config/labwc/menu.xml
      cp -f ${autostart} $HOME/.config/labwc/autostart
    '';
  in {
    description = "Generates a user configuration for labwc";
    wantedBy = [ "default.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = script;
    };
  };

  users.users."${username}" = {
    isNormalUser = true;
    initialPassword = password;
    extraGroups = [
      "systemd-journal"
    ];
  };

  users.users.root = {
    initialPassword = password;
  };

  services.bitcoind.regtest = {
    enable = true;
    extraConfig = ''
      server=1
      regtest=1
      [regtest]
      fallbackfee=0.00001
      port=18444
    '';
  };

  systemd.services.money-printer = {
    description = "Generates a bitcoin block";
    after = [ "bitcoind-miner.service" ];
    wantedBy = [ "default.target" ];
    serviceConfig = {
      Type = "oneshot";
      User = config.services.bitcoind.regtest.user;
      Group = config.services.bitcoind.regtest.group;
      Restart = "on-failure";
      RestartSec = "5s";
      startLimitBurst = 5;
      startLimitIntervalSec = 30;
      ExecStart = let
        bitcoinAddress = "bcrt1qrt4gr508nfltcfzv9nxnyxea96ghcytsh99flw";
        dataDir = config.services.bitcoind.regtest.dataDir;
      in pkgs.writeShellScript "bitcoin-miner.bash" ''
        export PATH=${lib.makeBinPath [ pkgs.bitcoind pkgs.bash pkgs.coreutils ]}
        numblocks=1

        height=$(bitcoin-cli -regtest -datadir=${dataDir} getblockcount)

        if [ "$height" -lt 101 ]; then
          numblocks=101
        fi

        bitcoin-cli -regtest -datadir=${dataDir} generatetoaddress $numblocks ${bitcoinAddress}
      '';
    };
  };

  systemd.timers.money-printer = {
    description = "Generates a bitcoin block periodically.";
    wantedBy = [ "timers.target" ];
    after = [ "bitcoind-miner.service" ];
    timerConfig = {
      OnBootSec="1m";
      OnCalendar="*-*-* *:*:00";
    };
  };

  services.libbitcoin-server.regtest = {
    enable = true;
    package = inputs.self.packages."${system}".libbitcoin-server;
    settings = {
      bitcoin.network = "regtest";
      inbound.bind = "127.0.0.1:19444";

      node = {
        require_witness = true;
        silent_start_height = 0;
        provide_filters = true;
      };

      bitcoind = {
        connections = 10;
        credential = "${username}:${password}";
      };

      sparrow = {
        bind = "127.0.0.1:50002";
        connections = 10;
      };

      manual.peer = "127.0.0.1:18444";
    };
  };

  system.stateVersion = "26.05";
}
