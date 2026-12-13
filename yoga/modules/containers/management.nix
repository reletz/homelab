{ pkgs, lib,  config, homelabDomain, ... }:
{
  virtualisation.arion.projects.homelab.settings = {
    services = {
      portainer = {
        service = {
          image = "portainer/portainer-ce@sha256:5511b5ce4f5d40edc4cacb639e1e901cb13483caebbe921fd8b2818bfe556d6a"; # was portainer/portainer-ce:latest
          
          ports = [ "9443:9443" ];
          
          volumes = [
            "/var/run/docker.sock:/var/run/docker.sock"
            "/var/lib/portainer/data:/data"
          ];
          
          labels = {
            "traefik.enable" = "true";
            "traefik.http.routers.portainer.rule" = "Host(`portainer.lan`)";
            "traefik.http.routers.portainer.entrypoints" = "web";
            "traefik.http.services.portainer.loadbalancer.server.port" = "9000";
          };
          
          networks = [ "internal-monitoring" ];
          
          restart = "unless-stopped";
        };
      };
    };
  };
} 
