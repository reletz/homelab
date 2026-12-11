{ pkgs, lib, config, homelabDomain, ... }:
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
      
      "shlink" = {
        service = {
          image = "shlinkio/shlink@sha256:248d38c8d7fdba90d9e0c3c7ea9e73ef73ec9f54f7f46faf8f369153cc889aab"; # was shlinkio/shlink:latest

          labels = {                                                
            "traefik.enable" = "true";                              
            "traefik.http.routers.shlink.rule" = "Host(`s.${homelabDomain}`)";                                          
            "traefik.http.routers.shlink.entrypoints" = "web";
            "traefik.http.services.shlink.loadbalancer.server.port" = "8080";                                           
          };

          environment = {
            DEFAULT_DOMAIN = "s.${homelabDomain}";
            IS_HTTPS_ENABLED = "yes";
          };

          volumes = [
            "/var/lib/shlink/data:/etc/shlink/data"
          ];
          networks = [ "external-network" "internal-monitoring" ];                                                                           
          restart = "unless-stopped";
        };
      };

     "shlink-client" = {
        service = {
          image = "shlinkio/shlink-web-client@sha256:732c291bcc099d6ff51038bcfba374be87494fa2916683a44d3135ea57cbe935"; # was shlinkio/shlink-web-client:latest

          labels = {
            "traefik.enable" = "true";                              
            "traefik.http.routers.shlink-client.rule" = "Host(`shlink.${homelabDomain}`)";                                          
            "traefik.http.routers.shlink-client.entrypoints" = "web";                                                                  
            "traefik.http.services.shlink-client.loadbalancer.server.port" = "8080";                                             
          };
          networks = [ "external-network" "internal-monitoring" ];                                                                           
          restart = "unless-stopped";
        };
      }; 
    };
  };
} 
