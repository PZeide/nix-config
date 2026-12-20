{
  asset,
  config,
  lib,
  pkgs,
  ...
}: {
  options.zeide.programs.graphical = with lib; {
    loupe = mkEnableOption "loupe (image viewer)";
    papers = mkEnableOption "papers (pdf viewer)";
    cider = mkEnableOption "cider (apple music player)";
    proton-vpn = mkEnableOption "proton-vpn (VPN)";
    teams = mkEnableOption "teams-for-linux";
    bruno = mkEnableOption "bruno (api testing)";
    onlyoffice = mkEnableOption "onlyoffice (office suite)";
    krita = mkEnableOption "krita (painting)";

    webapps = {
      keychronLauncher = mkEnableOption "keychron launcher";
      lamzuAurora = mkEnableOption "lamzu aurora";
    };
  };

  config = let
    cfg = config.zeide.programs.graphical;

    mkPackageIf = name: pkg:
      lib.mkIf (lib.attrByPath [name] false cfg) {
        home.packages = [pkg];
      };

    mkWebAppIf = name: {
      desktopName,
      icon,
      url,
      class,
    }:
      lib.mkIf (lib.attrByPath ["webapps" name] false cfg) {
        home.packages = [
          (pkgs.nix-webapps-lib.mkChromiumApp {
            appName = name;
            inherit desktopName icon url class;
          })
        ];
      };
  in
    lib.mkMerge [
      (mkPackageIf "loupe" pkgs.loupe)
      (mkPackageIf "papers" pkgs.papers)
      (mkPackageIf "cider" pkgs.zeide.cider)
      (mkPackageIf "proton-vpn" pkgs.proton-vpn)

      (lib.mkIf cfg.teams {
        home.packages = [pkgs.teams-for-linux];
        xdg.configFile."teams-for-linux/config.json".text = builtins.toJSON {
          multiAccount.enabled = true;
          performance.disableGpu = false;
        };
      })

      (mkPackageIf "bruno" pkgs.bruno)
      (mkPackageIf "onlyoffice" pkgs.onlyoffice-desktopeditors)
      (mkPackageIf "krita" pkgs.krita)

      (mkWebAppIf "keychronLauncher" {
        desktopName = "Keychron Launcher";
        icon = asset "icons/keychron.png";
        url = "https://launcher.keychron.com/";
        class = "__nix-webapps-keychron-launcher__-Default";
      })

      (mkWebAppIf "lamzuAurora" {
        desktopName = "LAMZU Aurora";
        icon = asset "icons/lamzu.png";
        url = "https://www.lamzu.net/";
        class = "__nix-webapps-lamzu-aurora__-Default";
      })
    ];
}
