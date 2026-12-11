{ config, pkgs, ... }:
{
  virtualisation.arion.projects.homelab.settings = {
    networks = {
      external-network = {
        driver = "bridge";
        # Fixed name and subnet: modules/exporters.nix relies on the gateway 172.30.0.1.
        driver_opts."com.docker.network.bridge.name" = "br-ext";
        ipam.config = [ { subnet = "172.30.0.0/24"; gateway = "172.30.0.1"; } ];
      };
      internal-monitoring = {
        driver = "bridge";
        internal = true;
      };
    };
  };
} 
