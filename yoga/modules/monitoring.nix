{ config, pkgs, ... }:
let
  # Gateway of the docker external-network bridge (fixed in containers/network.nix). Native
  # monitoring services listen only here: reachable by traefik/homepage containers on that
  # bridge, not from the LAN. Prometheus scrapes everything else through localhost.
  bridgeIp = "172.30.0.1";
in
{
  services.prometheus = {
    enable = true;
    listenAddress = bridgeIp;
    port = 9090;
    retentionTime = "30d";
    globalConfig = {
      scrape_interval = "60s";
      evaluation_interval = "60s";
    };
    scrapeConfigs = [
      { job_name = "node-exporter"; static_configs = [ { targets = [ "${bridgeIp}:9100" ]; } ]; }
      { job_name = "cadvisor"; scrape_interval = "90s"; static_configs = [ { targets = [ "${bridgeIp}:8081" ]; } ]; }
      { job_name = "traefik"; static_configs = [ { targets = [ "127.0.0.1:8082" ]; } ]; }  # published by the traefik container
      { job_name = "adguard"; static_configs = [ { targets = [ "127.0.0.1:9617" ]; } ]; }  # published by adguard-exporter
    ];
  };

  services.grafana = {
    enable = true;
    settings = {
      server = {
        http_addr = bridgeIp;
        http_port = 3000;
        domain = "grafana.lan";
        root_url = "https://grafana.lan";
      };
      security.secret_key = "$__file{${config.sops.secrets.grafana_secret_key.path}}";
      analytics.reporting_enabled = false;
    };
    provision.datasources.settings.datasources = [
      { name = "Prometheus"; type = "prometheus"; url = "http://${bridgeIp}:9090"; isDefault = true; }
    ];
  };

  sops.secrets.grafana_secret_key.owner = "grafana";

  networking.firewall.interfaces.br-ext.allowedTCPPorts = [ 9090 3000 ];
}
