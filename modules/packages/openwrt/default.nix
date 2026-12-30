{ pkgs, ... }:

let
  # OpenWrt expects its host dependencies in /usr/include and /usr/lib, where
  # nix's gcc never looks. An FHS sandbox puts the packages below at those
  # paths, so they must live here: adding them to home.packages has no effect
  # on the build.
  #
  # Usage:
  #   openwrt-env                 open a build shell
  #   openwrt-env make -j16       run a single command
  openwrt-env = pkgs.buildFHSEnv {
    name = "openwrt-env";

    targetPkgs =
      pkgs: with pkgs; [
        # toolchain
        binutils
        bison
        flex
        gcc15
        gettext
        gnum4
        gnumake
        pkg-config
        swig

        # libraries and headers
        elfutils
        elfutils.dev
        ncurses
        ncurses.dev
        openssl
        openssl.dev
        zlib
        zlib.dev
        zlib.static

        # scripting
        perl
        (python313.withPackages (ps: [ ps.setuptools ]))

        # tools checked for by include/prereq-build.mk, or used by packages
        bash
        bzip2
        coreutils
        curl
        diffutils
        file
        findutils
        gawk
        getopt
        git
        gnugrep
        gnused
        gnutar
        gzip
        openssh
        patch
        procps
        quilt
        rsync
        unzip
        util-linux
        wget
        which
        xz
        zstd
      ];

    profile = ''
      # Only the sandbox's own tools, not the ones from the calling shell.
      export PATH=/usr/bin:/usr/sbin
      export PKG_CONFIG_PATH=/usr/lib/pkgconfig:/usr/share/pkgconfig
      unset LD_LIBRARY_PATH
      # OpenWrt sets its own hardening flags.
      export NIX_HARDENING_ENABLE=
    '';

    runScript = pkgs.writeShellScript "openwrt-env-run" ''
      if [ $# -eq 0 ]; then
        export PS1='(openwrt) \w \$ '
        exec bash --norc
      fi
      exec "$@"
    '';
  };
in
{
  home.packages = [ openwrt-env ];
}
