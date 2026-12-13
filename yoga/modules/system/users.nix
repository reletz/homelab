{ pkgs, ... }:
{
  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.reletz = {
    isNormalUser = true;
    extraGroups = [ "networkmanager" "wheel" "docker" "git" ];
    packages = with pkgs; [
      tree
    ];
    shell = pkgs.fish;
  };
}
