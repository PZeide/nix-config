{
  config,
  lib,
  pkgs,
  ...
}: {
  options.zeide.udev = with lib; {
    keychron = mkEnableOption "rules for keychron keyboards";
    lamzu = mkEnableOption "rules for lamza mouse";
    heightbitdo = mkEnableOption "rules for 8bitdo controller in DInput mode";
  };

  config = let
    cfg = config.zeide.udev;

    keychronRules = ''
      # Allow all devices with idVendor=3434 (which is the case for Keychron Q1 HE)
      KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="3434", MODE="0660", TAG+="uaccess"

      # Hide the Q1 HE's analog gamepad interface so games select a real controller.
      SUBSYSTEM=="input", ATTRS{idVendor}=="3434", ATTRS{idProduct}=="0b10", ENV{ID_INPUT_JOYSTICK}=="1", ENV{ID_INPUT_JOYSTICK}=""
    '';

    lamzuRules = ''
      # Allow all devices with idVendor=373e (which is the case for Lamzu Maya X 8K + Dongle)
      KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="373e", MODE="0660", TAG+="uaccess"
    '';

    heightbitdoRules = ''
      # Allow all devices with idVendor=2dc8 (which is the case for 8BitDo Ultimate Wireless 2 Controller)
      KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="2dc8", MODE="0660", TAG+="uaccess"
    '';
  in {
    services.udev.packages = lib.singleton (pkgs.writeTextFile
      {
        name = "nixcfg-udev-rules";
        text = lib.concatStringsSep "\n" (
          lib.optional cfg.keychron keychronRules
          ++ lib.optional cfg.lamzu lamzuRules
          ++ lib.optional cfg.heightbitdo heightbitdoRules
        );
        destination = "/etc/udev/rules.d/70-nixcfg.rules";
      });
  };
}
