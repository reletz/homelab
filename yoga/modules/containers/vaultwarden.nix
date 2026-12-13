{ homelabDomain, ... }:
{
  virtualisation.arion.projects.homelab.settings = {
    services = {
      "vaultwarden" = {
        service = {
          image = "vaultwarden/server@sha256:bbe684a02d6b0db54256ff88eac9754f4519284a7b26314afc241fd7d0918191"; # was vaultwarden/server:latest-alpine

          volumes = [
            "/var/lib/vaultwarden/data:/data"
          ];

          environment = {
            DOMAIN = "https://pass.${homelabDomain}";
            SIGNUPS_ALLOWED = "false";
          };

          labels = {
            "traefik.enable" = "true";
            "traefik.http.routers.vaultwarden.rule" = "Host(`pass.${homelabDomain}`)";
            "traefik.http.routers.vaultwarden.entrypoints" = "web";
            "traefik.http.services.vaultwarden.loadbalancer.server.port" = "80";
          };

          networks = [ "external-network" "internal-monitoring" ];

          restart = "unless-stopped";
        };
      };
    };
  };
}
