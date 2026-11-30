{
  config,
  lib,
  pkgs,
  ...
}:

# BCM43602 WiFi. brcmfmac is the right driver: broadcom_sta (wl) does not
# support this chip, so wl and the other open drivers are blacklisted to
# let brcmfmac win.
let
  cfg = config.hardware.macbookpro14-2.wifi;

  # brcmfmac needs a board NVRAM file for correct power and country
  # settings; without it you get auth failures. The copy in this public
  # repo has no MAC address, so the host supplies its own.
  nvram = pkgs.runCommand "brcmfmac43602-nvram" { } ''
    dir=$out/lib/firmware/brcm
    mkdir -p "$dir"
    {
      ${lib.optionalString (cfg.macAddress != null) "echo macaddr=${cfg.macAddress}"}
      cat ${./brcmfmac43602-pcie.txt}
    } > "$dir/brcmfmac43602-pcie.Apple Inc.-MacBookPro14,2.txt"
  '';
in
{
  options.hardware.macbookpro14-2.wifi.macAddress = lib.mkOption {
    type = lib.types.nullOr (lib.types.strMatching "([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}");
    default = null;
    example = "00:11:22:33:44:55";
    description = ''
      This machine's WiFi MAC address, written as `macaddr=` at the top of
      the brcmfmac NVRAM file. Set it from the host's own configuration.
      With `null` the line is left out and the firmware picks the address.
    '';
  };

  config = {
    boot.blacklistedKernelModules = [
      "wl"
      "b43"
      "bcma"
      "brcmsmac"
      "ssb"
    ];

    hardware.firmware = [ nvram ];
    hardware.wirelessRegulatoryDatabase = true;

    networking.networkmanager.wifi.macAddress = "permanent";
    networking.networkmanager.wifi.scanRandMacAddress = false;
  };
}
