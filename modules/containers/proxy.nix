{ pkgs, lib, config, homelabDomain, ... }:
let
  # Dashboard basic auth lives in sops (secrets/secrets.yaml, key traefik_users, htpasswd
  # format). Traefik reads it from the file provider, because labels cannot use env files.
  dashboardAuth = pkgs.writeText "traefik-dashboard-auth.yml" ''
    http:
      middlewares:
        dashboard-auth:
          basicAuth:
            usersFile: /run/secrets/traefik_users
  '';
  # Services that run natively on the host (not as containers) are routed via the file provider.
  nativeServices = pkgs.writeText "traefik-native-services.yml" ''
    http:
      routers:
        grafana:
          rule: Host(`grafana.lan`)
          entryPoints: [ web ]
          service: grafana
      services:
        grafana:
          loadBalancer:
            servers:
              - url: http://172.30.0.1:3000
  '';
in
{
  virtualisation.arion.projects.homelab.settings = {
    services = {
      "traefik" = {
        service = {
          image = "traefik@sha256:31267173a15b4944e797a76ffd9c419707c8d8b32fe5b610f80cd0cfa05f372d"; # was traefik:v3.6
          
          ports = [
            "80:80"
            "443:443"
            "8080:8080"
            "127.0.0.1:8082:8082" # prometheus metrics, scraped by the native prometheus
          ];
          
          volumes = [
            "/var/run/docker.sock:/var/run/docker.sock"
            "/var/lib/traefik/acme.json:/acme.json"
            "/var/lib/traefik:/etc/traefik"
            "${dashboardAuth}:/etc/traefik/dynamic/dashboard-auth.yml:ro"
            "${nativeServices}:/etc/traefik/dynamic/native-services.yml:ro"
            "${config.sops.secrets."traefik_users".path}:/run/secrets/traefik_users:ro"
          ];
          
          command = [
            "--api.insecure=true"
            "--providers.docker=true"
            "--providers.docker.exposedbydefault=false"
            "--providers.file.directory=/etc/traefik/dynamic"
            "--providers.file.watch=true" 
            "--entryPoints.web.address=:80"
            "--entryPoints.websecure.address=:443"
            "--ping=true"
            "--accesslog=true"
            "--metrics.prometheus=true"
            "--metrics.prometheus.entrypoint=metrics"
            "--entrypoints.metrics.address=:8082"
          ];
          
          labels = {
            "traefik.enable" = "true";
            
            # Dashboard router - pakai homelabDomain dari module args
            "traefik.http.routers.traefik-dashboard.rule" = 
              "Host(`traefik.lan`) || Host(`traefik-${homelabDomain}`)";
            "traefik.http.routers.traefik-dashboard.entrypoints" = "web";
            "traefik.http.routers.traefik-dashboard.middlewares" = "dashboard-auth@file";
            
            # Ping router
            "traefik.http.routers.traefik-ping.rule" = 
              "Host(`traefik-${homelabDomain}`) && Path(`/ping`)";
            "traefik.http.routers.traefik-ping.service" = "ping@internal";
            "traefik.http.routers.traefik-ping.entrypoints" = "web";
            "traefik.http.routers.traefik-ping.priority" = "100";
            
            # Dashboard service
            "traefik.http.services.traefik-dashboard.loadbalancer.server.port" = "8080";
          };
          
          networks = [ "external-network" "internal-monitoring" ];
          
          restart = "unless-stopped";
        };
      };

      "cloudflared" = {
        service = {
          image = "cloudflare/cloudflared@sha256:cfe98613e211b393c5dd7dfd7adc4d302a16d87d7601b5f193edf343cc1e0254"; # was cloudflare/cloudflared:latest
          env_file = [ config.sops.secrets."cloudflared_env".path ];
          
          command = [
            "tunnel"
            "--no-autoupdate"
            "run"
          ];
          
          networks = [ "external-network" "internal-monitoring"];
          
          restart = "unless-stopped";
        };
      };
    };
  };
} 
