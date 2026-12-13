# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, lib, pkgs, ... }:
{
  imports =
    [
      ./hardware-configuration.nix
      ./modules/secrets.nix
      ./modules/exporters.nix
      ./modules/monitoring.nix
      ./modules/containers/network.nix
      ./modules/containers/proxy.nix
      #./modules/containers/crikket.nix
      ./modules/containers/monitoring.nix
      ./modules/containers/management.nix 
      ./modules/containers/utils.nix
      #./modules/containers/odoo.nix
      ./modules/containers/nginx.nix
      ./modules/system/boot.nix
      ./modules/system/networking.nix
      ./modules/system/locale.nix
      ./modules/system/users.nix
      ./modules/system/shell.nix
      ./modules/system/packages.nix
      ./modules/system/nix.nix
      ./modules/system/laptop.nix
      ./modules/services/ssh.nix
      ./modules/services/tailscale.nix
      ./modules/services/dns.nix
    ];

   
 

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # console = {
  #   font = "Lat2-Terminus16";
  #   keyMap = "us";
  #   useXkbConfig = true; # use xkb.options in tty.
  # };

  # Enable the X11 windowing system.
  # services.xserver.enable = true

  # Configure keymap in X11
  # services.xserver.xkb.layout = "us";
  # services.xserver.xkb.options = "eurosign:e,caps:escape";

  # Enable CUPS to print documents.
  # services.printing.enable = true;

  # Enable sound.
  # services.pulseaudio.enable = true;
  # OR
  # services.pipewire = {
  #   enable = true;
  #   pulse.enable = true;
  # };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;

  # Enable Docker
  virtualisation.docker.enable = true;

  virtualisation.arion = {
    backend = "docker";
  };

  services.cockpit = {
    enable = true;
    port = 9091;
    # Cockpit rejects any browser origin not listed here ("bad Origin" -> connection failed).
    allowed-origins = [ "https://192.168.0.161:9091" "https://yoga-homelab:9091" "https://100.87.14.109:9091" ];
    settings.WebService.AllowUnencrypted = false;
  };

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "25.11"; # Did you read the comment?

}
