{ config, ... }:
{
  networking.firewall.interfaces.br-ext.allowedTCPPorts = [ 3003 ];

  virtualisation.arion.projects.homelab.settings = {
    services = {
      adguard-exporter = {
        service = {
          image = "ebrianne/adguard-exporter@sha256:03b2fda733121eb7de3310362bc1b5bc0a7b2d93aca6946a6b5c31e97f4cd85b"; # was ebrianne/adguard-exporter:latest
          env_file = [ config.sops.secrets."adguard_exporter_env".path ];
          environment = {
            adguard_protocol = "http";
            adguard_hostname = "yoga-homelab";
            adguard_port = "3003";
            adguard_username = "reletz";
            port = "9617";
          };

          ports = [ "127.0.0.1:9617:9617" ]; # scraped by the native prometheus
          networks = [ "external-network" "internal-monitoring" ];

          restart = "unless-stopped";
        };
      };
    };
  };
}
