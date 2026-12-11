{ pkgs, lib, config, homelabDomain, ... }:
{
  virtualisation.arion.projects.homelab.settings = {
    docker-compose.volumes = {
      grafana-data = {};
      prometheus-data = {};
    };    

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

      grafana = {
        service = {
          image = "grafana/grafana@sha256:0dcf4655bb133fe9f477dadc16c89b28d3da234b4598221ea693c391ac0d68b2"; # was grafana/grafana:latest
          volumes = [
            "grafana-data:/var/lib/grafana"
          ];
          environment = {
            GF_SERVER_DOMAIN = "grafana.lan";
            GF_SERVER_ROOT_URL = "https://grafana.lan";
            # Database: Grafana default (sqlite in the grafana-data volume).
          };
          labels = {
            "traefik.enable" = "true";
            "traefik.http.routers.grafana.rule" = "Host(`grafana.lan`)";
            "traefik.http.routers.grafana.entrypoints" = "web";
            "traefik.http.services.grafana.loadbalancer.server.port" = "3000";
          };
          restart = "unless-stopped";
          networks = [ "external-network" "internal-monitoring" ];
        };
      };

      prometheus = {
        service = {
          image = "prom/prometheus@sha256:e04987641b57704f408e31f6373ba4138ecf27cb4a165d24aabb6c38fddd0f06"; # was prom/prometheus:latest
          volumes = [
            "prometheus-data:/prometheus"
            "/etc/nixos/modules/containers/prometheus.yml:/etc/prometheus/prometheus.yml:ro"
          ];
          restart = "unless-stopped";
          networks = [ "external-network" "internal-monitoring" ];
        };
      };

      cadvisor = {
        service = {
          image = "gcr.io/cadvisor/cadvisor@sha256:3de2bd5203120b866d74a9b283b2ffb8ec382fbf9dc321814700c6ea6f44ec57"; # was gcr.io/cadvisor/cadvisor:latest
          volumes = [
            "/:/rootfs:ro"
            "/var/run:/var/run:ro"
            "/sys:/sys:ro"
            "/var/lib/docker:/var/lib/docker:ro"
          ];
          restart = "unless-stopped";

          networks = [ "internal-monitoring" ];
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

          networks = [ "internal-monitoring" ];

          restart = "unless-stopped";
        };
      };

      node-exporter = {
        service = {
          image = "prom/node-exporter@sha256:7296504d4ada44b7d7ab4431e27e9f9900d8488f8d55842f4b12ae2704e16dfe"; # was prom/node-exporter:latest
          
          volumes = [
            "/proc:/host/proc:ro"
            "/sys:/host/sys:ro"
            "/:/rootfs:ro,rslave"
          ];

          command = [
            "--path.procfs=/host/proc"
            "--path.sysfs=/host/sys"
            "--path.rootfs=/rootfs"
            "--collector.filesystem.mount-points-exclude=^/(sys|proc|dev|host|etc)($$|/)"

            "--collector.os"          # Info OS (Ubuntu/Debian versi berapa, dsb)
            "--collector.uname"       # Info Kernel
          ];

          networks = [ "internal-monitoring" ];

          restart = "unless-stopped";
        };
      };
    };
  };
} 
