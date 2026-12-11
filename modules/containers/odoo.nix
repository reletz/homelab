{ pkgs, lib, config, homelabDomain, ... }:
{
  sops.secrets.odoo_env = { };
  virtualisation.arion.projects.homelab.settings = {
    services = {
      "odoo" = {
        service = {
          image = "odoo:17.0";
          env_file = [ config.sops.secrets."odoo_env".path ];

          labels = {
            "traefik.enable" = "true";
            "traefik.http.routers.odoo.rule" = "Host(`odoo.${homelabDomain}`) || Host(`odoo.lan`)";
            "traefik.http.routers.odoo.entrypoints" = "web";
            "traefik.http.services.odoo.loadbalancer.server.port" = "8069";
          };

          environment = {
            HOST = "192.168.200.220";
            USER = "odoo";
          };

          volumes = [
            "/var/lib/odoo:/var/lib/odoo"
            "/home/reletz/odoo/custom_addons:/mnt/extras-addons"
            "/home/reletz/odoo/config:/etc/odoo"
          ];
          
          networks = [ "external-network" "internal-monitoring" ];
          
          restart = "unless-stopped";
        };
      };
    };
  };
  
  systemd.services.odoo-autodeploy = {
    description = "Auto deploy Odoo on git changes";
    path = [ pkgs.git pkgs.docker ];  # pastiin git & docker ada di PATH
    serviceConfig = {
      Type = "oneshot";
      User = "reletz";
      WorkingDirectory = "/home/reletz/odoo";  # sesuaikan path repo kamu
    };
    script = ''
      git fetch origin main
      LOCAL=$(git rev-parse HEAD)
      REMOTE=$(git rev-parse origin/main)
      if [ "$LOCAL" != "$REMOTE" ]; then
        echo "Changes detected, deploying..."
        git pull origin main
        docker restart odoo
      fi
    '';
  };

  systemd.timers.odoo-autodeploy = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnBootSec = "5m";
      OnUnitActiveSec = "5m";
      Unit = "odoo-autodeploy.service";
    };
  };
}
