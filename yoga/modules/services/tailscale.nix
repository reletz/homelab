{ ... }:
{
  # Tailscale (SSH for management)
  services.tailscale = {
    enable = true;
    useRoutingFeatures = "both";
  };
}
