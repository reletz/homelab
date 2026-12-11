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
    ];

  # Use the systemd-boot EFI boot loader.
  boot.loader = {
     systemd-boot.enable=false;
     grub = {
       enable = true;
       device = "nodev";
       efiSupport = true;
       efiInstallAsRemovable = true;
     };
  };
   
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

  # Set your time zone.
  time.timeZone = "Asia/Jakarta";

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";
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

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.reletz = {
    isNormalUser = true;
    extraGroups = [ "networkmanager" "wheel" "docker" "git" ];
    packages = with pkgs; [
      tree
    ];
    shell = pkgs.fish;
  };

  # Set a terminal;
  programs.fish.enable = true;

  # Enable Docker
  virtualisation.docker.enable = true;

  virtualisation.arion = {
    backend = "docker";
  };

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  environment.systemPackages = with pkgs; [
    bind
    btop
    curl
    fastfetch
    git
    htop
    iperf3
    kubectl
    kubernetes-helm
    lm_sensors
    lazydocker
    ncdu
    nmap
    talosctl
    tmux
    vim
    wget
  ];

  nixpkgs.config.allowUnfree = true;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];  

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };

  # Enable the OpenSSH daemon.
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "no"; 
    };
    openFirewall = true;
  };

  # Tailscale (SSH for management)
  services.tailscale = {
    enable = true;
    useRoutingFeatures = "both";
  };

  services.iperf3 = {
    enable = true;
  };

  services.cockpit = {
    enable = true;
    port = 9091;
    # Cockpit rejects any browser origin not listed here ("bad Origin" -> connection failed).
    allowed-origins = [ "https://192.168.0.161:9091" "https://yoga-homelab:9091" "https://100.87.14.109:9091" ];
    settings.WebService.AllowUnencrypted = false;
  };

  services.adguardhome = {
    enable = true;
    # You can select any ip and port, just make sure to open firewalls where needed
    settings = {
      # Web UI bind address (replaces the deprecated services.adguardhome.host/port).
      http.address = "0.0.0.0:3003";
      dns = {
        upstream_dns = [
          # Example config with quad9
          "9.9.9.9#dns.quad9.net"
          "149.112.112.112#dns.quad9.net"
          # Uncomment the following to use a local DNS service (e.g. Unbound)
          # Additionally replace the address & port as needed
          "127.0.0.1:5335"
        ];
      };
      filtering = {
        protection_enabled = true;
        filtering_enabled = true;

        parental_enabled = false;  # Parental control-based DNS requests filtering.
        safe_search = {
          enabled = false;  # Enforcing "Safe search" option for search engines, when possible.
        };
      };
      # The following notation uses map
      # to not have to manually create {enabled = true; url = "";} for every filter
      # This is, however, fully optional
      filters = map(url: { enabled = true; url = url; }) [
        "https://adguardteam.github.io/HostlistsRegistry/assets/filter_9.txt"  # The Big List of Hacked Malware Web Sites
        "https://adguardteam.github.io/HostlistsRegistry/assets/filter_11.txt"  # malicious url blocklist
      ];
    };
  };

  services.unbound = {
    enable = true;
    settings = {
      server = {
        interface = [ "127.0.0.1" "172.17.0.1" "172.21.0.1" ];
        port = 5335;
        access-control = [ "127.0.0.1 allow" "172.17.0.1/16 allow" "172.21.0.0/16 allow" ];
        prefetch = true;
        hide-identity = true;
        hide-version = true;
      };
      forward-zone = [
        {
          name = ".";
          forward-tls-upstream = true;
          forward-addr = [
            "9.9.9.9#dns.quad9.net"
            "149.112.112.112#dns.quad9.net"
            "1.1.1.1#cloudflare-dns.com"
            "1.0.0.1#cloudflare-dns.com"
          ];
        }
      ];
    };
  };

  services.power-profiles-daemon.enable = false;
  services.tlp = {
    enable = true;
    settings = {
      STOP_CHARGE_THRESH_BAT0 = 1;
    };
  };

  # Lid
  services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
    HandleLidSwitchDocked = "ignore";
    HandleLidSwitchExternalPower = "ignore";
  };

  # Never suspend/hibernate: this laptop is a server. (extraConfig was removed in 26.11,
  # and its old trailing ";" made systemd ignore these lines anyway.)
  systemd.sleep.settings.Sleep = {
    AllowSuspend = "no";
    AllowHibernation = "no";
    AllowHybridSleep = "no";
    AllowSuspendThenHibernate = "no";
  };

  # Alias for better typing
  environment.shellAliases = {
    rebuild = "sudo nixos-rebuild switch";

    conf = "sudo vim /etc/nixos/configuration.nix";
   
    update = "sudo nix-channel --update";

    clean = "sudo nix-collect-garbage -d";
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
