{ config, pkgs, ... }:
let
  # Gateway address of the docker "external-network" bridge (fixed in containers/network.nix).
  # The exporters listen only here, so containers on that bridge (prometheus) can scrape them
  # and nothing else (LAN, tailscale) can.
  bridgeIp = "172.30.0.1";
in
{
  # Allow binding to the bridge address before docker has created the bridge at boot.
  boot.kernel.sysctl."net.ipv4.ip_nonlocal_bind" = 1;

  services.prometheus.exporters.node = {
    enable = true;
    listenAddress = bridgeIp;
    port = 9100;
    enabledCollectors = [ "os" ];
  };

  services.cadvisor = {
    enable = true;
    listenAddress = bridgeIp;
    port = 8081; # 8080 is taken by traefik
  };

  # Only the scrape ports, only from the docker bridge.
  networking.firewall.interfaces.br-ext.allowedTCPPorts = [ 9100 8081 ];
}
