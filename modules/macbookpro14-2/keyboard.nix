{ pkgs, ... }:
{
  # fnmode=2: the F-row acts as media keys by default (Fn+key for F1-F12).
  boot.extraModprobeConfig = ''
    options hid_apple fnmode=2
  '';

  # Let the "video" group set the keyboard backlight without sudo.
  services.udev.extraRules = ''
    ACTION=="add|change", SUBSYSTEM=="leds", KERNEL=="spi::kbd_backlight", RUN+="${pkgs.coreutils}/bin/chmod 0664 /sys%E{DEVPATH}/brightness", RUN+="${pkgs.coreutils}/bin/chgrp video /sys%E{DEVPATH}/brightness"
  '';
}
