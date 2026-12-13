{ pkgs, lib, config, homelabDomain, ... }:
{
  virtualisation.arion.projects.homelab.settings = {
    services = {
      uptime-kuma = {
        service = {
          image = "louislam/uptime-kuma@sha256:70233f4acb5163fd2a59a49909cf01e44415cecff13dba69e3a86647a2919f83"; # was louislam/uptime-kuma:1
          
          ports = [ "3001:3001" ];
          
          volumes = [
            "/var/lib/uptime-kuma:/app/data"
            "/var/run/docker.sock:/var/run/docker.sock"
          ];
          
          labels = {
            "traefik.enable" = "true";
            "traefik.http.routers.uptime.rule" = "Host(`uptime.lan`) || Host(`uptime-${homelabDomain}`)";
            "traefik.http.routers.uptime.entrypoints" = "web";
            "traefik.http.services.uptime.loadbalancer.server.port" = "3001";
          };
          
          networks = [ "internal-monitoring" "external-network" ];
          
          restart = "unless-stopped";
        };
      };

      homepage = {
        service = {
          image = "ghcr.io/gethomepage/homepage@sha256:62d91aa40aaa6ce04facb0d378d683f0b1e1b55c5d529153ecf589d87e5fd35e"; # was ghcr.io/gethomepage/homepage:latest
          env_file = [ config.sops.secrets."homepage_env".path ];
          
          volumes = [
            "/var/lib/homepage/config:/app/config"
            "/var/run/docker.sock:/var/run/docker.sock:ro"
          ];
          
          environment = {
            HOMEPAGE_ALLOWED_HOSTS = "homepage.lan, home.${homelabDomain}";
            




          };
          
          labels = {
            "traefik.enable" = "true";
            "traefik.http.routers.homepage.rule" = "Host(`homepage.lan`) || Host(`home.${homelabDomain}`)";
            "traefik.http.routers.homepage.entrypoints" = "web";
            "traefik.http.services.homepage.loadbalancer.server.port" = "3000";
          };
          
          networks = [ "external-network" "internal-monitoring" ];
          
          restart = "unless-stopped";
        };
      };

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
