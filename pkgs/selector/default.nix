{ lib
, keys
, stdenv
, fetchurl
, coreutils
, gnupg
, autoPatchelfHook
}: let
  platform = {
    x86_64-linux = "linux-x64";
    aarch64-linux = "linux-arm64";
  }."${stdenv.hostPlatform.system}";
in stdenv.mkDerivation (finalAttrs: {
  pname = "libbitcoin-selector";
  version = "4.0.10784";

  nativeBuildInputs = [ coreutils gnupg autoPatchelfHook ];
  buildInputs = [ stdenv.cc.cc.lib ];

  preUnpack = let
    publicKey = keys.mienkphi;
    signature = fetchurl {
      url = "https://github.com/libbitcoin/libbitcoin-system/releases/download/v${finalAttrs.version}/selector-${platform}.asc";
      sha256 = {
        linux-x64 = "sha256-kFWPCeq5M1lqt4FOmVmMLmTOBr8/+OIl57HHGCpKYzc=";
        linux-arm64 = "sha256-EWxnswas180Ksg4GnTQ4e0/j1n2kim0cxiTZypkltVk=";
      }."${platform}";
    };
  in ''
    pushd $(mktemp -d)
    export GNUPGHOME=./gnupg
    mkdir -m 700 -p $GNUPGHOME
    ln -s $src ./selector-${platform}
    ln -s ${signature} ./selector-${platform}.asc
    gpg --import ${publicKey}
    gpg --verify ./selector-${platform}.asc
    popd
  '';

  src = fetchurl {
    url = "https://github.com/libbitcoin/libbitcoin-system/releases/download/v${finalAttrs.version}/selector-${platform}";
    sha256 = {
      linux-x64 = "sha256-K4EGaTFRwpVl6rc2zXHBo7QQgPYlTkuU2CdGyTlCQ18=";
        linux-arm64 = "sha256-T2C0qenQ3rIpGZvmWu66b1pFTJbCbT+hIHE7ezP7zaM=";
    }."${platform}";
  };

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    install ${finalAttrs.src} $out/bin/selector-${platform}

    runHook postInstall
  '';

  meta = {
    description = "A utility to help select the best libbitcoin server (bs) binary for your platform.";
    homepage = "https://libbitcoin.org";
    mainProgram = "selector-${platform}";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [ emmanuelrosa ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
