{
  config,
  lib,
  inputs,
  pkgs,
  ...
}: {
  options.zeide.programs.discord-phoenix = with lib; {
    enable = mkEnableOption "Discord Phoenix with Sunbird";
  };

  imports = [
    inputs.nixcord.homeModules.nixcord
  ];

  config = let
    cfg = config.zeide.programs.discord-phoenix;
    colors = config.lib.stylix.colors.withHashtag;
  in
    lib.mkIf cfg.enable {
      programs.nixcord = {
        enable = true;
        discord.phoenix = {
          enable = true;
          clientMod = "sunbird";

          sunbird.themes.stylix = pkgs.writeText "stylix.theme.css" ''
            /* @name Stylix */
            /* @mode ${config.stylix.polarity} */
            :root {
              --bg-tertiary: ${colors.base00};
              --bg-secondary: ${colors.base01};
              --bg-primary: ${colors.base00};
              --bg-elevated: ${colors.base02};
              --accent-color: ${colors.base0D};
              --text-normal: ${colors.base05};
              --text-muted: ${colors.base04};
              --ui-border-color: ${colors.base02};
            }
          '';
        };

        config.plugins.sunbird = {
          call-timer.enable = true;
          clear-urls.enable = true;
          stream-codec-selector.enable = true;

          desktop-themes = {
            enable = true;
            theme = "file:stylix.theme.css";
          };
        };
      };
    };
}
