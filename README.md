# nixos-modules

Reusable NixOS modules. This flake has **no `nixpkgs` input**; consumers use their own `pkgs`.

There is no catch-all default module. Import only the modules you need.

## `aic8800d80`

Out-of-tree driver and unfree firmware for the AICSemi AIC8800D80 USB WiFi 6 chipset, including UGREEN AX900 (`368b:8d88`).

The adapter cold-boots as USB mass storage (`a69c:5724`) and needs a SCSI eject to become WiFi (`a69c:8d80` / UGREEN `368b:8d88`). The module ships that udev rule and disables USB autosuspend for those device IDs so the radio does not drop.

It also sets `ps_on=0` on `aic8800_fdrv` to disable 802.11 power save, which this chipset needs in order to hold a link. `networking.networkmanager.wifi.powersave` has no effect here: the driver registers cfg80211 `.set_power_mgmt` but its body is `#if 0`-ed out and silently returns success, and the module parameter is `S_IRUGO`, so load time is the only chance to set it.

NixOS wraps the package (`aic8800d80-unstable`, zstd). The module allows unfree names with the prefix `aic8800d80`. A bare pname allowlist is not enough.

### Use from another flake

```nix
{
  inputs.nixos-modules.url = "github:MoodyLondon/nixos-modules";

  outputs =
    { nixpkgs, nixos-modules, ... }:
    {
      nixosConfigurations.example = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit nixos-modules; };
        modules = [ ./configuration.nix ];
      };
    };
}
```

```nix
{ nixos-modules, ... }:
{
  imports = [ nixos-modules.nixosModules.aic8800d80 ];
}
```

## `macbookpro14-2`

Hardware support for the MacBook Pro 13" 2017 Touch Bar (A1706, MacBookPro14,2). `nixosModules.macbookpro14-2` imports all of the parts below; each part is also exported on its own.

| Module | What it does |
| --- | --- |
| `macbookpro14-2-wifi` | BCM43602 on `brcmfmac`: blacklists the competing drivers, installs the board NVRAM file, pins NetworkManager to the permanent MAC |
| `macbookpro14-2-touchbar` | Out-of-tree `apple-ib-drv` modules for the T1 iBridge chip, plus `tb-fnmode-toggle` |
| `macbookpro14-2-keyboard` | `hid_apple fnmode=2` and keyboard-backlight permissions for the `video` group |
| `macbookpro14-2-bluetooth` | Enables Bluetooth (in-kernel driver) |
| `macbookpro14-2-audio` | `sof-firmware` |
| `macbookpro14-2-efi` | `boot.loader.efi.canTouchEfiVariables = false`, required for Apple firmware |

The trackpad needs no module: the in-kernel driver handles it.

The NVRAM file here carries no MAC address, because this repo is public. Set the machine's own from the host:

```nix
{ nixos-modules, ... }:
{
  imports = [ nixos-modules.nixosModules.macbookpro14-2 ];
  hardware.macbookpro14-2.wifi.macAddress = "00:11:22:33:44:55";
}
```

The NVRAM file sets `ccode=GB`. The Touch Bar driver is last built against kernel 6.18.
