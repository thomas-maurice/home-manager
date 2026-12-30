{
  config,
  pkgs,
  lib,
  ...
}:
let
  # pwgen 2.08 has K&R-style function defs that clang 19+ rejects.
  # Pin its stdenv to llvm 17 until nixpkgs ships a patch.
  pwgen-patched = pkgs.pwgen.override {
    stdenv = pkgs.llvmPackages_18.stdenv;
  };

  # nixd 2.9.4 does not build with LLVM 22 or newer, and nixpkgs defaults to 23.
  nixd-llvm21 = pkgs.nixd.override {
    llvmPackages = pkgs.llvmPackages_21;
  };

  # devenv builds its own Nix 2.35 fork on top of nixComponents_git, which
  # nixpkgs moved to libgit2 2.x. The fork still needs the 1.9 API.
  devenv-libgit2_1 = pkgs.devenv.override {
    nixd = nixd-llvm21;
    nixVersions = pkgs.nixVersions // {
      nixComponents_git = pkgs.nixVersions.nixComponents_git.overrideScope (
        _: _: { inherit (pkgs) libgit2; }
      );
    };
  };
in
{
  # Packages for all platforms
  home.packages = with pkgs; [
    # general console environment
    age
    atuin
    bat
    btop
    chezmoi
    curl
    # provided through nix direnv
    # direnv
    devenv-libgit2_1
    fastfetch
    fzf
    # git
    gawk
    gnupg
    htop
    imagemagick
    jq
    lazygit
    # nixpkgs' metadata check can't find powerline under its package name.
    (powerline.overrideAttrs { dontCheckPythonMetadata = true; })
    pwgen
    qrencode
    rclone
    rsync
    ripgrep
    tmux
    tree
    unzip
    wget
    wireguard-tools
    yq-go
    zellij

    # development
    # cargo to compile rust stuff
    cargo
    rustc
    # qmk
    # qmk
    ## editors
    neovim
    vim

    ## neovim
    luarocks
    nodejs_24 # needed for npm

    ## go
    delve
    go
    goimports-reviser
    goreleaser
    gosimports
    gofumpt
    golangci-lint
    golines
    gomodifytags
    gopls

    ## orm stuff
    goose
    atlas

    ## protobuf
    buf
    grpcurl
    protobuf
    protobufc
    protoc-gen-connect-go
    protoc-gen-go
    protoc-gen-go-grpc
    protoc-gen-connect-go
    protoc-go-inject-tag

    ## cloud stuff
    # awscli
    # azure-cli
    consul
    google-cloud-sdk
    k9s
    kind
    ko
    kubectl
    kubectx
    kubelogin-oidc
    kubernetes-helm
    kustomize
    krew
    # minio-client
    skaffold
    sops
    temporal-cli
    vault-bin

    # database stuff
    postgresql
    natscli
    nats-server
    nsc

    # nix specific things
    nil
    nixd-llvm21
    nixfmt
    nvd

    # the equivalent of 'build-essentials' on ubuntu
    # or base-devel on arch, to be able to have at least
    # a basic c compiler available
    autoconf
    automake
    bison
    flex
    fontforge
    gnumake
    gcc
    libiconv
    libtool
    makeWrapper
    pkg-config

    # misc
    ffmpeg
    irssi
    yt-dlp
    pandoc
    mtr

    # Lua
    lua5_4
    luarocks
  ];

  home.activation.report-changes = lib.hm.dag.entryAnywhere ''
    if [ -n "''${oldGenPath:-}" ]; then
      echo ""
      ${pkgs.nvd}/bin/nvd diff "$oldGenPath" "$newGenPath"
    else
      echo "First generation - nothing to compare"
    fi
  '';

  fonts.fontconfig.enable = true;
}
