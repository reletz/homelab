{ ... }:
{
  # Enable Docker
  virtualisation.docker.enable = true;

  virtualisation.arion = {
    backend = "docker";
  };
}
