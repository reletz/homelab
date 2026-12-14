{ pkgs, ... }:
{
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
    opentofu
    sops
  ];
}
