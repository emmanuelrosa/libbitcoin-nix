{ config, pkgs, lib, ... }:

let
  instances = config.services.libbitcoin-server;
  cfg = config.services.libbitcoin-server;
in {
  options.services.libbitcoin-server = lib.mkOption {
    description = "Instances of libbitcoin server (bs).";
    default = {};
    type = lib.types.attrsOf (lib.types.submodule ({name, ...}: {
      options = {
        enable = lib.mkEnableOption "Whether to enable the libbitcoin server (bs)";
        
        package = lib.mkOption {
          type = lib.types.package;
          description = "The libbitcoin-server package.";
        };

        user = lib.mkOption {
          type = lib.types.str;
          default = "libbitcoin-bs-${name}";
        };

        group = lib.mkOption {
          type = lib.types.str;
          default = "libbitcoin-bs-${name}";
        };

        dataDir = lib.mkOption {
          type = lib.types.path;
          default = "/var/lib/libbitcoin-server-${name}";
          description = "The top-level directory where data is stored";
        };

        settings = lib.mkOption {
          type = (pkgs.formats.ini {}).type;
          description = "The libbitcoin server configuration";
          default = {};
          example = lib.literalExpression ''
            {
              bitcoin.network = "regtest";
              admin.bind = "127.0.0.1:28080";
              native.bind = "127.0.0.1:28180";

              bitcoind = {
                bind = "127.0.0.1:18444";
                connections = 10;
                credential = "satoshi:mypassword";
              };

              sparrow = {
                bind = "127.0.0.1:80001";
                connections = 10;
              };
            }
          '';
        };
      };
    }));
  };

  config = lib.mkIf (instances != {}) {
    users.users = lib.mapAttrs' (name: cfg: lib.nameValuePair cfg.user {
      group = cfg.group;
      home = cfg.dataDir;
      isSystemUser = true;
    }) instances;

    users.groups = lib.mapAttrs' (name: cfg: lib.nameValuePair cfg.group {}) instances;

    systemd.tmpfiles.rules = lib.mapAttrsToList (name: cfg:
      "d '${cfg.dataDir}' 0770 '${cfg.user}' '${cfg.group}' - -"
    ) instances;

    systemd.services = lib.mapAttrs' (name: cfg: let 
      configFile = pkgs.writeText "libbitcoin-server-${name}.cfg" ''
        [folders]
        root = ${cfg.dataDir}

        ${lib.generators.toINI { listsAsDuplicateKeys = true; } cfg.settings}
      '';
    in lib.nameValuePair "libbitcoin-${name}" {
      description = "libbitcoin node and query server - ${name}";
      after = [ "network.target" ];
      wantedBy = [ "multi-user.target" ];

      serviceConfig = {
        User = cfg.user;
        Group = cfg.group;
        WorkingDirectory = cfg.dataDir;
        ProtectSystem = "full";
        ProtectHome = true;
        PrivateTmp = true;
        NoNewPrivileges = true;
        PrivateDevices = true;
        MemoryDenyWriteExecute = true;
        Restart = "on-failure";
        ExecStart = "${lib.getExe cfg.package} -a -c ${configFile}";
      };
    }) instances;
  };

  meta = {
    maintainers = with lib.maintainers; [ emmanuelrosa ];
  };
}
