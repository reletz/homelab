{ config, homelabDomain, ... }:
{
  virtualisation.arion.projects.homelab.settings = {
    services = {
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
    };
  };
}
