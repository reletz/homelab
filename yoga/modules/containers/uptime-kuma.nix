{ homelabDomain, ... }:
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
    };
  };
}
