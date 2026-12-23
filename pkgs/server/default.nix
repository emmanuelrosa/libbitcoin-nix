{ lib
, keys
, stdenv
, fetchurl
, coreutils
, gnupg
, autoPatchelfHook
, extensions ? null
}: let
  platform = {
    x86_64-linux = "linux-x64";
    aarch64-linux = "linux-arm64";
  }."${stdenv.hostPlatform.system}";

  build = if extensions == null then platform else "${platform}-${extensions}";
in stdenv.mkDerivation (finalAttrs: {
  pname = "libbitcoin-server";
  version = "4.0.4587";

  nativeBuildInputs = [ coreutils gnupg autoPatchelfHook ];
  buildInputs = [ stdenv.cc.cc.lib ];

  preUnpack = let
    publicKey = keys.mienkphi;
    signature = fetchurl {
      url = "https://github.com/libbitcoin/libbitcoin-server/releases/download/v${finalAttrs.version}/bs-${build}.asc";
      sha256 = {
        linux-x64 = "sha256-b+E3yfYKyR6GP/HFch9jw2VaZpXbeerUy6DoAd17Odo=";
        linux-x64-sse41 = "sha256-DEuathCD7mufrfmipe7C5fduiqcdVo2IyiOINuEs/YA=";
        linux-x64-shani = "sha256-qzfOaohTVyBD3rqUfais3n/cJE6s4nWheqUIPaFkBI8=";
        linux-x64-avx2 = "sha256-UlasWp0TIT9WbVV4/2Viy8kkrjOULyiZyJ0DhmdEre0=";
        linux-x64-avx2-shani = "sha256-2HcPL9Rj0gvlnH0QETcnaDKAxVwwGADlXK6nB+jV03U=";
        linux-x64-avxifma = "sha256-omZWNM7f82Pf0ykeq6wYs4j+2YJdhJFugndGAXegZM0=";
        linux-x64-avx512 = "sha256-DZaU1bvn3ffVyqG08+uutTAvh2u+CxCuFbGnXpPSWrk=";
        linux-x64-avx512-avxifma = "sha256-2BE5v0RM15a2AXWv6+F0OmCi7fxVwCy5Fx41Dqtkcu8=";
        linux-x64-avx512ifma = "sha256-LH6ikvDnXIYuxySzRls+cbJ/945i0D/KgJ7FBl1Okwc=";
        linux-arm64 = "sha256-8qTzlqzzxJasA3BEWddTRBllekYrULLClrn2oXYUKto=";
        linux-arm64-sha2 = "sha256-Gwy9FbJX0BSrE14E9+wpKGeXoGNPB+PkUixdNaxv17A=";
        linux-arm64-sha3 = "sha256-/hgkxMDqAe+59RHA8pnhscVwVJt7C907qjLN4Ktlf4I=";
      }."${build}";
    };
  in ''
    pushd $(mktemp -d)
    export GNUPGHOME=./gnupg
    mkdir -m 700 -p $GNUPGHOME
    ln -s $src ./bs-${build}
    ln -s ${signature} ./bs-${build}.asc
    gpg --import ${publicKey}
    gpg --verify ./bs-${build}.asc
    popd
  '';

  src = fetchurl {
    url = "https://github.com/libbitcoin/libbitcoin-server/releases/download/v${finalAttrs.version}/bs-${build}";
    sha256 = {
      linux-x64 = "sha256-O7zg6b2dK/jO6chLx1xOEckfIfz/tboTTi99WuIte+8=";
      linux-x64-sse41 = "sha256-u535LT45rL6I30FOdR/b+HUgOoY0VvPPnPev1cJtcMw=";
      linux-x64-shani = "sha256-zilT/2/J+mrq6Qx4h6SBEXf8MpypyVh7E+AGTkfwkhg=";
      linux-x64-avx2 = "sha256-0T3J3h3ETQZGwsuFNQvhJk50X7kk80sq6SQfbE8mOt0=";
      linux-x64-avx2-shani = "sha256-gAkFl5t/U3AJHfEBNoV8SmGeWiXJ0c/5b22/6kSTHcU=";
      linux-x64-avxifma = "sha256-gN7JZdztpRprgQpNEWZt2FPBMptVPKFATaEGhoJRAP8=";
      linux-x64-avx512 = "sha256-1OEwjV/+M17cGuRq8pu+uhQvd0t0rmuaPuZYNCBS2yg=";
      linux-x64-avx512-avxifma = "sha256-LY9sILk+OSQbxlpbbGtwWKpmzd5J2qtaXTaNyIr3sAU=";
      linux-x64-avx512ifma = "sha256-jfPUeqSp9LqG4bJkvTTVtdJAecfUj1q1igzq4Ad/QRw=";
      linux-arm64 = "sha256-x9m5qomTx7GmAkvwpcSEXaaX15FqAnNjt/BIlVg9vik=";
      linux-arm64-sha2 = "sha256-srHAn16IataGOEX13nx2jq09zIKogkPe8PvvIqVojJA=";
      linux-arm64-sha3 = "sha256-f6Ai+TyH7/Eywfz6p5/KqESMMG483Dc1lSOBJMkiD3o=";
    }."${build}";
  };

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    install ${finalAttrs.src} $out/bin/bs-${build}

    runHook postInstall
  '';

  meta = {
    description = "The libbitcoin bitcoin full node and query server.";
    homepage = "https://libbitcoin.org";
    mainProgram = "bs-${build}";
    license = lib.licenses.agpl3Plus;
    maintainers = with lib.maintainers; [ emmanuelrosa ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
