{ ... }:
{
  # Set a terminal;
  programs.fish.enable = true;

  # Alias for better typing
  environment.shellAliases = {
    rebuild = "sudo nixos-rebuild switch";

    conf = "vim /etc/nixos/yoga/configuration.nix";

    update = "nix flake update --flake /etc/nixos";

    clean = "sudo nix-collect-garbage -d";
  };
}
