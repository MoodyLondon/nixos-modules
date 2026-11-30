{ pkgs, ... }:
{
  hardware.firmware = [ pkgs.sof-firmware ];
}
