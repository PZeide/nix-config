{
  config,
  lib,
  pkgs,
  ...
}: {
  options.zeide.network = with lib; {
    enable = mkEnableOption "network config";
    enableWireless = mkEnableOption "wireless (using wpa_supplicant)";
    enableCloudflareDns = mkEnableOption "Cloudflare DNS with DoT";
    useNetworkDnsConnections = mkOption {
      type = types.listOf types.str;
      default = [];
      description = ''
        Exact NetworkManager connection names that should use their network's
        DNS servers without DNS-over-TLS instead of the global Cloudflare DNS.
        A dispatcher applies runtime-only systemd-resolved settings on connection
        activation, DHCP renewal, and reapply. Saved profiles are not modified.
      '';
    };
    enableFirewall = mkOption {
      type = types.bool;
      default = false;
      description = ''
        Whether to enable default firewall with strict rules.
        By default, no incoming connections are accepted.
      '';
    };
  };

  config = let
    cfg = config.zeide.network;
  in
    lib.mkIf cfg.enable {
      networking = {
        nameservers = lib.optionals cfg.enableCloudflareDns [
          "1.1.1.1#one.one.one.one"
          "1.0.0.1#one.one.one.one"
        ];

        networkmanager = {
          enable = true;
          dns = "systemd-resolved";
          dispatcherScripts = lib.optionals (cfg.useNetworkDnsConnections != []) [
            {
              source = pkgs.writeShellScript "connection-dns" ''
                set -euo pipefail

                case "$2" in
                  up|vpn-up|dhcp4-change|dhcp6-change|reapply) ;;
                  *) exit 0 ;;
                esac

                use_network_dns=false
                for connection in ${lib.escapeShellArgs cfg.useNetworkDnsConnections}; do
                  if [[ "''${CONNECTION_ID-}" == "$connection" ]]; then
                    use_network_dns=true
                    break
                  fi
                done

                if "$use_network_dns"; then
                  # Preserve search domains for short internal names.
                  read -r -a domains <<< "''${IP4_DOMAINS-} ''${IP6_DOMAINS-} ''${VPN_IP4_DOMAINS-} ''${VPN_IP6_DOMAINS-}"
                  ${pkgs.systemd}/bin/resolvectl dnsovertls "$1" no
                  ${pkgs.systemd}/bin/resolvectl domain "$1" "''${domains[@]}" '~.'
                ${lib.optionalString cfg.enableCloudflareDns ''
                  elif [[ -z "''${VPN_IP_IFACE-}" ]]; then
                    # General queries use global Cloudflare DNS on other links.
                    # Leave VPN routing and connection-specific domains intact.
                    ${pkgs.systemd}/bin/resolvectl default-route "$1" no
                ''}
                fi
              '';
            }
          ];
        };

        firewall = {
          enable = cfg.enableFirewall;
          # Required by some VPN services
          checkReversePath = "loose";
        };
      };

      services.resolved = {
        enable = true;

        settings.Resolve = {
          DNSOverTLS =
            if cfg.enableCloudflareDns
            then "true"
            else "opportunistic";
        };
      };

      users.users.${config.zeide.user} = {
        extraGroups = ["networkmanager"];
      };
    };
}
