{
  system,
  config,
  inputs,
  ...
}: {
  imports = [inputs.agenix.nixosModules.default];

  environment.systemPackages = [inputs.agenix.packages.${system}.default];

  age.identityPaths = ["/var/lib/agenix/host.agekey"];

  age.secrets = let
    secret = file: ../secrets/${file};
  in {
    wakatime-key = {
      file = secret "wakatime-key.age";
      owner = config.zeide.user;
      group = "users";
    };

    flowicons-license = {
      file = secret "flowicons-license.age";
      owner = config.zeide.user;
      group = "users";
    };
  };
}
