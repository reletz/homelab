{ ... }:
{
  services.cockpit = {
    enable = true;
    port = 9091;
    # Cockpit rejects any browser origin not listed here ("bad Origin" -> connection failed).
    allowed-origins = [ "https://192.168.0.161:9091" "https://yoga-homelab:9091" "https://100.87.14.109:9091" ];
    settings.WebService.AllowUnencrypted = false;
  };
}
