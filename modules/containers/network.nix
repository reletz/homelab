{ config, pkgs, ... }:
{
  virtualisation.arion.projects.homelab.settings = {
    networks = {
      external-network = {
        driver = "bridge";
      };
      internal-monitoring = {
        driver = "bridge";
        internal = true;
      };
    };
  };
} 
