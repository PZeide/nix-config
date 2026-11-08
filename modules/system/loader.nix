{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.zeide.loader;

  compatibilityLibraries = with pkgs; [
    libxcrypt-legacy
    libffi
    libyaml
    libmd
  ];

  extraLibraries =
    compatibilityLibraries
    ++ cfg.extraLibraries;
in {
  options.zeide.loader = with lib; {
    enable = mkEnableOption "foreign ELF binaries and AppImages";

    extraLibraries = mkOption {
      type = types.listOf types.package;
      default = [];
      example = literalExpression "with pkgs; [ icu libnotify ]";
      description = ''
        Additional packages made available to both nix-ld and appimage-run.
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    programs.nix-ld = {
      enable = true;

      libraries =
        extraLibraries
        ++ (pkgs.appimageTools.defaultFhsEnvArgs.multiPkgs pkgs);
    };

    programs.appimage = {
      enable = true;
      binfmt = true;
      package = pkgs.appimage-run.override {
        extraPkgs = _: extraLibraries;
      };
    };
  };
}
