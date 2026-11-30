{
  description = "Reusable NixOS modules";

  outputs = _: {
    nixosModules = {
      aic8800d80 = ./modules/aic8800d80;

      # MacBook Pro 13" 2017 Touch Bar. The first is the bundle of the rest.
      macbookpro14-2 = ./modules/macbookpro14-2;
      macbookpro14-2-wifi = ./modules/macbookpro14-2/wifi;
      macbookpro14-2-touchbar = ./modules/macbookpro14-2/touchbar;
      macbookpro14-2-keyboard = ./modules/macbookpro14-2/keyboard.nix;
      macbookpro14-2-bluetooth = ./modules/macbookpro14-2/bluetooth.nix;
      macbookpro14-2-audio = ./modules/macbookpro14-2/audio.nix;
      macbookpro14-2-efi = ./modules/macbookpro14-2/efi.nix;
    };
  };
}
