{ pkgs, lib, config, homelabDomain, ... }:
{
    virtualisation.arion.projects.homelab.settings = {
        services = {
            nginx = {
                service = {
                    image = "nginx@sha256:15306c4d74667b1bc983f3683fd35331b2eceb1325c860df6905b568b3a0ebbb"; # was nginx:alpine
                    volumes = [ 
                        "/srv/www:/usr/share/nginx/html:ro" 
                        "/var/run/docker.sock:/var/run/docker.sock"
                        "/srv/nginx:/etc/nginx/conf.d:ro"
                    ];
                    networks = [ "external-network" "internal-monitoring" ];
                    restart = "unless-stopped";
                };
            };
        };
    };
}