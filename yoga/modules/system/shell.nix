{ ... }:
{
  # Set a terminal;
  programs.fish.enable = true;

  # Alias for better typing
  environment.shellAliases = {
    rebuild = "sudo nixos-rebuild switch";

    conf = "sudo vim /etc/nixos/configuration.nix";

    update = "sudo nix-channel --update";

    clean = "sudo nix-collect-garbage -d";
  };
}
