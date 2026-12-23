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
  pname = "libbitcoin-explorer";
  version = "4.0.2995";

  nativeBuildInputs = [ coreutils gnupg autoPatchelfHook ];
  buildInputs = [ stdenv.cc.cc.lib ];

  preUnpack = let
    publicKey = keys.mienkphi;
    signature = fetchurl {
      url = "https://github.com/libbitcoin/libbitcoin-explorer/releases/download/v${finalAttrs.version}/bx-${platform}.asc";
      sha256 = {
        linux-x64 = "sha256-HdlEd2U+1scFt+0lOgeaaY6MGrFb3zRuKOQ/c1VKU0w=";
        linux-arm64 = "sha256-tv2yDvwlVZy+ouO64MgiWji1qASWwOhkbj4BWUhPgb8=";
      }."${platform}";
    };
  in ''
    pushd $(mktemp -d)
    export GNUPGHOME=./gnupg
    mkdir -m 700 -p $GNUPGHOME
    ln -s $src ./bx-${platform}
    ln -s ${signature} ./bx-${platform}.asc
    gpg --import ${publicKey}
    gpg --verify ./bx-${platform}.asc
    popd
  '';

  src = fetchurl {
    url = "https://github.com/libbitcoin/libbitcoin-explorer/releases/download/v${finalAttrs.version}/bx-${platform}";
    sha256 = {
      linux-x64 = "sha256-B9NzU3DGHhzX85P9RtmbcShrKL9piQeJBwAwKSbcRC4=";
      linux-arm64 = "sha256-J+GV8CzdHaL0UiFNBPgckxEEt7rsY/b8/WyzFXX59ts=";
    }."${platform}";
  };

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    install ${finalAttrs.src} $out/bin/bx-${platform}

    runHook postInstall
  '';

  meta = {
    description = "The libbitcoin explorer command-line utility.";
    homepage = "https://libbitcoin.org";
    mainProgram = "bx-${platform}";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [ emmanuelrosa ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
