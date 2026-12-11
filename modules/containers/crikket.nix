{ pkgs, lib, config, homelabDomain, ... }:
{
  virtualisation.arion.projects.homelab.settings = {

    services = {
      "crikket-postgres" = {
        service = {
          image = "postgres:17-alpine";
          container_name = "crikket-postgres";
          restart = "unless-stopped";
          environment = {
            POSTGRES_USER             = "\${POSTGRES_USER:-postgres}";
            POSTGRES_PASSWORD         = "\${POSTGRES_PASSWORD:-}";
            POSTGRES_DB               = "\${POSTGRES_DB:-crikket}";
            POSTGRES_HOST_AUTH_METHOD = "\${POSTGRES_HOST_AUTH_METHOD:-trust}";
          };
          ports = [ "\${POSTGRES_PORT:-5432}:5433" ];
          volumes = [
            "/var/lib/crikket/postgres:/var/lib/postgresql/data"
          ];
          healthcheck = {
            test     = [ "CMD-SHELL" "pg_isready -U \${POSTGRES_USER:-postgres} -d \${POSTGRES_DB:-crikket}" ];
            interval = "10s";
            timeout  = "5s";
            retries  = 10;
          };
        };
      };

      "crikket-migrate" = {
        service = {
          image       = "ghcr.io/redpangilinan/crikket-server:latest";
          restart     = "no";
          env_file    = [ "/var/lib/crikket/apps/server/.env" ];
          depends_on = {
            "crikket-postgres".condition = "service_healthy";  # bukan "postgres"
          };
          environment = {
            NODE_ENV = "production";
          };
          command = [ "bun" "run" "--filter" "@crikket/db" "db:migrate" ];
        };
      };

      "crikket-server" = {
        service = {
          image       = "ghcr.io/redpangilinan/crikket-server:latest";
          container_name = "crikket-server";
          restart     = "unless-stopped";
          networks = [ "external-network" "internal-monitoring"];
          env_file    = [ "/var/lib/crikket/apps/server/.env" ];
          depends_on = {
            "crikket-postgres".condition = "service_healthy";  # bukan "postgres"
            "crikket-migrate".condition  = "service_completed_successfully";  # bukan "migrate"
          };
          labels = {
            "traefik.enable" = "true";

            # Server/API (port 3000)
            "traefik.http.routers.crikket-server.rule" = "Host(`crikket.${homelabDomain}`) && PathPrefix(`/api`)";
            "traefik.http.routers.crikket-server.entrypoints" = "web";
            "traefik.http.services.crikket-server.loadbalancer.server.port" = "3000";
          };
          environment = {
            NODE_ENV = "production";
            PORT     = "3000";
          };
          healthcheck = {
            test     = [ "CMD" "bun" "-e" "fetch('http://localhost:3000').then((response) => process.exit(response.ok ? 0 : 1)).catch(() => process.exit(1))" ];
            interval = "10s";
            timeout  = "5s";
            retries  = 12;
          };
        };
      };

      "crikket-web" = {
        service = {
          image       = "crikket-web:local";
          container_name = "crikket-web";
          restart     = "unless-stopped";
          env_file    = [ "/var/lib/crikket/apps/web/.env" ];
          networks = [ "external-network" "internal-monitoring"];
          depends_on = {
            "crikket-server".condition = "service_healthy";  # bukan "server"
          };
          environment = {
            NODE_ENV = "production";
          };
          labels = {
            "traefik.enable" = "true";

            # Web (port 3001)
            "traefik.http.routers.crikket-web.rule" = "Host(`crikket.${homelabDomain}`)";
            "traefik.http.routers.crikket-web.entrypoints" = "web";
            "traefik.http.services.crikket-web.loadbalancer.server.port" = "3001";
          };
          healthcheck = {
            test     = [ "CMD" "bun" "-e" "fetch('http://localhost:3001').then((response) => process.exit(response.ok ? 0 : 1)).catch(() => process.exit(1))" ];
            interval = "10s";
            timeout  = "5s";
            retries  = 12;
          };
        };
      };
    };
  };
}
