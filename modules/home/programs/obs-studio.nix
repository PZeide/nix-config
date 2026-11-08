{
  config,
  lib,
  pkgs,
  ...
}: {
  options.zeide.programs.obs-studio = with lib; {
    enable = mkEnableOption "obs-studio";
  };

  config = let
    cfg = config.zeide.programs.obs-studio;
  in
    lib.mkIf cfg.enable {
      programs.obs-studio = {
        enable = true;

        package = pkgs.obs-studio;

        plugins = with pkgs.obs-studio-plugins; [
          obs-vkcapture
          obs-pipewire-audio-capture
          obs-vaapi
        ];
      };
    };
}
