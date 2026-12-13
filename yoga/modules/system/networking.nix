{ ... }:
{
  boot.kernel.sysctl = {
    "net.ipv4.ip_forward" = 1;
    "net.ipv6.conf.all.forwarding" = 1;
  };

  networking = {
    hostName = "yoga-homelab";

    firewall = {
      enable = true;
      interfaces.enp2s0.allowedTCPPorts = [ 53 80 443 22 ]; # DNS, Web, SSH
      interfaces.enp2s0.allowedUDPPorts = [ 53 67 68 ];     # DNS, DHCP

      interfaces.docker0.allowedTCPPorts = [ 53 5335 ];
      interfaces.docker0.allowedUDPPorts = [ 53 5335 ];

      trustedInterfaces = ["tailscale0" "enp2s0"];
      interfaces.tailscale0.allowedTCPPorts = [ 22 9443 ];

      allowedTCPPorts = [ 80 443 5201 ];
      allowedUDPPorts = [ 41641 5201 ];

      checkReversePath = "loose";
    };

    interfaces.enp2s0 = {
      ipv4.addresses = [{
        address = "192.168.0.161"; # IP Yoga di sisi kabel
        prefixLength = 24;
      }];
    };

    # Declared explicitly: after the 26.11 upgrade NetworkManager treats enp2s0 as
    # "connected (externally)" and no longer applies its saved profile, which used to be
    # the only source of this default route. Without it the host has no internet/DNS upstream.
    defaultGateway = {
      address = "192.168.0.1";
      interface = "enp2s0";
    };

    networkmanager.enable = true;
  };

  services.iperf3 = {
    enable = true;
  };
}
