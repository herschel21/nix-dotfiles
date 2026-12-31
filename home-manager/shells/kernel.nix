# ARM64 Linux kernel builds. Open with: kshell
# The cross compiler is GCC 13; host tools use the default GCC of nixpkgs-kernel.
{ pkgs }:

let
  cross = pkgs.pkgsCross.aarch64-multiplatform.buildPackages;
in
pkgs.mkShell {
  nativeBuildInputs = with pkgs; [
    cross.gcc13
    gnumake
    flex
    bison
    bc
    perl
    python3
    pkg-config
    cpio
    kmod
    rsync
    lz4
    dtc
    qemu
    python3Packages.dtschema
  ];
  buildInputs = with pkgs; [
    openssl
    elfutils
    ncurses
    zlib
  ];
  hardeningDisable = [ "all" ];

  ARCH = "arm64";
  CROSS_COMPILE = "aarch64-unknown-linux-gnu-";
}
