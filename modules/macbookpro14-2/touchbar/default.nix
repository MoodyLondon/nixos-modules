{ config, pkgs, ... }:

# Touch Bar on the T1 iBridge chip, through the out-of-tree apple-ib-drv
# modules (see package.nix).
{
  boot.extraModulePackages = [
    (config.boot.kernelPackages.callPackage ./package.nix { })
  ];
  boot.kernelModules = [
    "apple_ibridge"
    "apple_ib_tb"
  ];
  hardware.apple.touchBar.enable = true;

  # Let the "input" group switch fnmode without sudo.
  services.udev.extraRules = ''
    ACTION=="add|change", SUBSYSTEM=="hid", DRIVERS=="apple-ib-touchbar", ATTR{fnmode}!="", RUN+="${pkgs.coreutils}/bin/chmod 0664 /sys%p/fnmode", RUN+="${pkgs.coreutils}/bin/chgrp input /sys%p/fnmode"
  '';

  # `tb-fnmode-toggle` flips the Touch Bar between function and media keys.
  environment.systemPackages = [
    (pkgs.writeShellScriptBin "tb-fnmode-toggle" (builtins.readFile ./tb-fnmode-toggle.sh))
  ];
}
