{ lib
, writeShellApplication
, bash
, coreutils
, nix 
, libbitcoin-server
, libbitcoin-explorer
, libbitcoin-selector
}:
writeShellApplication {
  name = "fetch-sources";
  runtimeInputs = [ coreutils nix ];

  text = ''
    server_templates=(
      'https://github.com/libbitcoin/libbitcoin-server/releases/download/v@VERSION@/bs-@BUILD@'
      'https://github.com/libbitcoin/libbitcoin-server/releases/download/v@VERSION@/bs-@BUILD@.asc'
    )

    server_builds=(
      'linux-x64'
      'linux-x64-sse41'
      'linux-x64-shani'
      'linux-x64-avx2'
      'linux-x64-avx2-shani'
      'linux-x64-avxifma'
      'linux-x64-avx512'
      'linux-x64-avx512-avxifma'
      'linux-x64-avx512ifma'
      'linux-arm64'
      'linux-arm64-sha2'
      'linux-arm64-sha3'
    )

    for template in "''${server_templates[@]}"; do
      for build in "''${server_builds[@]}"; do
        url=''${template//@VERSION@/${libbitcoin-server.version}}
        url=''${url//@BUILD@/$build}
        echo "Downloading $url"
        nix hash convert --hash-algo sha256 --to sri "$(nix-prefetch-url "$url")"
      done
    done

    explorer_templates=(
      'https://github.com/libbitcoin/libbitcoin-explorer/releases/download/v@VERSION@/bx-@BUILD@'
      'https://github.com/libbitcoin/libbitcoin-explorer/releases/download/v@VERSION@/bx-@BUILD@.asc'
    )

    explorer_builds=(
      'linux-x64'
      'linux-arm64'
    )

    for template in "''${explorer_templates[@]}"; do
      for build in "''${explorer_builds[@]}"; do
        url=''${template//@VERSION@/${libbitcoin-explorer.version}}
        url=''${url//@BUILD@/$build}
        echo "Downloading $url"
        nix hash convert --hash-algo sha256 --to sri "$(nix-prefetch-url "$url")"
      done
    done

    selector_templates=(
      'https://github.com/libbitcoin/libbitcoin-system/releases/download/v@VERSION@/selector-@BUILD@'
      'https://github.com/libbitcoin/libbitcoin-system/releases/download/v@VERSION@/selector-@BUILD@.asc'
    )

    selector_builds=(
      'linux-x64'
      'linux-arm64'
    )

    for template in "''${selector_templates[@]}"; do
      for build in "''${selector_builds[@]}"; do
        url=''${template//@VERSION@/${libbitcoin-selector.version}}
        url=''${url//@BUILD@/$build}
        echo "Downloading $url"
        nix hash convert --hash-algo sha256 --to sri "$(nix-prefetch-url "$url")"
      done
    done
  '';
}
