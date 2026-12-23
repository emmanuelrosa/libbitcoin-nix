# libbitcoin-nix

[NixOS](https://nixos.org) packages for [libbitcoin](https://libbitcoin.org).


## Quick start

To get the best performance out of libbitcoin server, you should run a build optimized for your platform. The easiest way to determine which build to use is to run the selector program:

``
$ nix run github:emmanuelrosa/libbitcoin-nix#libbitcoin-selector

bs-linux-x64-avxifma
``

In the example above, the selector recommends the *avxifma* build. This translates to the Nix package *libbitcoin-server-avxifma*:

``
$ nix shell github:emmanuelrosa/libbitcoin-nix#libbitcoin-server-avxifma
``

## Try libbitcoin in a virtual machine

This Nix flake includes a NixOS virtual machine configuration you can build to try out libbitcoin in regtest. The VM includes a minimal Wayland desktop, a web browser, Sparrow wallet, Bitcoin Core, libbitcoin server, and a money printer that generates regtest coins automatically. 

``
$ nixos build-vm github:emmanuelrosa/libbitcoin-nix#regtest

./result/bin/run-nixos-vm
``

Log in with the username and password *satoshi*. Then, open the web browser and go to http://127.0.0.1:28180 to access the libbitcoin admin UI. You should see a new block every minute or so.

To set up Sparrow Wallet, connect to the private Electrum server using the address 127.0.0.1:50002. You'll then be connected to libbitcoin's "sparrow interface"; There's no ElectrumX or electrs installed. To receive bitcoin, create a native segwit wallet using the following 12-word seed:

1. pass
2. sun
3. talk
4. style
5. strategy
6. useful
7. bread
8. minimum
9. town
10. voyage
11. asthma
12. decade

The money printer will dump bitcoin into the first address in that wallet. Go ahead and play.

libbitcoin's explorer (bx) is also installed. You can access it via the terminal (Alacritty).
