# Everything for the MacBook Pro 13" 2017 Touch Bar (A1706, MacBookPro14,2).
# Each file is also exported on its own from flake.nix, so a host can take
# the parts instead of the bundle.
{
  imports = [
    ./wifi
    ./touchbar
    ./keyboard.nix
    ./bluetooth.nix
    ./audio.nix
    ./efi.nix
  ];
}
