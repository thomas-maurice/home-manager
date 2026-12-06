{ config, ... }:

{
  # Personal scripts, installed to ~/bin (vendored as out-of-store symlinks).
  # The executable bit comes from the file in the repo.
  home.file."bin/issue-ssh-certs".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/home-manager/modules/packages/scripts/bin/issue-ssh-certs";
  home.file."bin/ssh-cert-valid".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.config/home-manager/modules/packages/scripts/bin/ssh-cert-valid";
}
