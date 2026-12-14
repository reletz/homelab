{ config, pkgs, inputs, ... }:
{
  # Secrets live encrypted in ../secrets/secrets.yaml (sops + age) and are decrypted
  # at activation into /run/secrets (root-only, tmpfs). Never put plaintext secrets in
  # Nix files: everything evaluated here ends up world-readable in /nix/store.
  #
  # Each entry is a ready-to-use env file (KEY=VALUE lines) for one container, consumed
  # through `env_file = [ config.sops.secrets.<name>.path ];` in the arion services.
  #
  # Edit:  sudo SOPS_AGE_KEY_FILE=/var/lib/sops-nix/key.txt sops secrets/secrets.yaml
  sops = {
    defaultSopsFile = ../secrets/secrets.yaml;
    age.keyFile = "/var/lib/sops-nix/key.txt";

    secrets = {
      cloudflared_env = { };
      homepage_env = { };
      adguard_exporter_env = { };
      traefik_users = { }; # htpasswd line(s) for the traefik dashboard
      proxmox_env = { owner = "reletz"; };
    };
  };
}
