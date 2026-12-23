{
  description = "A Nix flake for libbitcoin";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/master";
  };

  outputs = inputs: {
    keys = {
      mienkphi = ./keys/mienkphi.asc;
    };

    nixosConfigurations.regtest = inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = [
        inputs.self.nixosModules.libbitcoin-server
        ./nixos/regtest-configuration.nix
      ];

    };

    nixosModules.libbitcoin-server = import ./modules/libbitcoin-server.nix;

    packages = builtins.mapAttrs (system: pkgs: (if system == "x86_64-linux" || system == "aarch64-linux" then {
      fetch-sources = pkgs.callPackage ./pkgs/fetch-sources {
        inherit (inputs.self.packages."${system}") libbitcoin-server;
        inherit (inputs.self.packages."${system}") libbitcoin-explorer;
        inherit (inputs.self.packages."${system}") libbitcoin-selector;
      };

      libbitcoin-selector = pkgs.callPackage ./pkgs/selector {
        keys = inputs.self.keys;
      };

      libbitcoin-explorer = pkgs.callPackage ./pkgs/explorer {
        keys = inputs.self.keys;
      };

      libbitcoin-server = pkgs.callPackage ./pkgs/server {
        keys = inputs.self.keys;
      };

      default = inputs.self.packages.${system}.libbitcoin-server;
    } else {}) //
    (if system == "x86_64-linux" then {
      libbitcoin-server-sse41 = pkgs.callPackage ./pkgs/server {
        keys = inputs.self.keys;
        extensions = "sse41";
      };

      libbitcoin-server-shani = pkgs.callPackage ./pkgs/server {
        keys = inputs.self.keys;
        extensions = "shani";
      };

      libbitcoin-server-avx2 = pkgs.callPackage ./pkgs/server {
        keys = inputs.self.keys;
        extensions = "avx2";
      };

      libbitcoin-server-avx2-shani = pkgs.callPackage ./pkgs/server {
        keys = inputs.self.keys;
        extensions = "avx2-shani";
      };

      libbitcoin-server-avxifma = pkgs.callPackage ./pkgs/server {
        keys = inputs.self.keys;
        extensions = "avxifma";
      };

      libbitcoin-server-avx512 = pkgs.callPackage ./pkgs/server {
        keys = inputs.self.keys;
        extensions = "avx512";
      };

      libbitcoin-server-avx512-avxifma = pkgs.callPackage ./pkgs/server {
        keys = inputs.self.keys;
        extensions = "avx512-avxifma";
      };

      libbitcoin-server-avx512fima = pkgs.callPackage ./pkgs/server {
        keys = inputs.self.keys;
        extensions = "avx512fima";
      };
    } else (if system == "aarch64-linux" then {
      libbitcoin-server-sha2 = pkgs.callPackage ./pkgs/server {
        keys = inputs.self.keys;
        extensions = "sha2";
      };

      libbitcoin-server-sha3 = pkgs.callPackage ./pkgs/server {
        keys = inputs.self.keys;
        extensions = "sha3";
      };
    } else {}))
    ) inputs.nixpkgs.legacyPackages;
  };
}
