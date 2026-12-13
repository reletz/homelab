{ homelabDomain, ... }:
{
  virtualisation.arion.projects.homelab.settings = {
    services = {
      "bentopdf" = {
        service = {
          image = "bentopdfteam/bentopdf-simple@sha256:f96da8c4a347880b891d66aa2ebfa6b63f76277dafcfcdfa40c8e6b92c59ef44"; # was bentopdfteam/bentopdf-simple:latest

          labels = {
            "traefik.enable" = "true";
            "traefik.http.routers.bentopdf.rule" = "Host(`pdf.${homelabDomain}`)";
            "traefik.http.routers.bentopdf.entrypoints" = "web";
            "traefik.http.services.bentopdf.loadbalancer.server.port" = "8080";
          };

          networks = [ "internal-monitoring" ];

          restart = "unless-stopped";
        };
      };
    };
  };
}
