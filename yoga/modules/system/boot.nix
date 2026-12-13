{ ... }:
{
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
}
