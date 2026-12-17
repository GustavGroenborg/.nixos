# WIP
let
  username     = "gcrg";
  hostname     = "t480";
  stateVersion = "25.11";
in
{ config, pkgs, inputs, ... }: {
  
  imports = [
    ./hardware-configuration.nix
    ../../common/default-configuration.nix
    ../../common/desktop-environments/kde.nix
  ];

  # Passing variables to modules imported above
  custom.identity = {
    inherit username hostname stateVersion;
  };
  
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelParams = [ "mem_sleep_default=deep" ];

  environment.systemPackages = [
    inputs.stregsystemet-cli.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;

  # Enable touchpad support (enabled default in most desktopManager).
  # TODO: automated configuration file, write `services.xserver.libinput.enable, but this option has been renamed. Consider making an issue for this.
  # services.libinput.enable = false;
  # services.libinput.touchpad.sendEventsMode = "disabled";

  networking.firewall = rec {
    allowedTCPPortRanges = [ { from = 1714; to = 1764; } ];
    allowedUDPPortRanges = allowedTCPPortRanges;
  };

  home-manager.users."${username}" = {
    imports = [
      ../../common/default-home.nix
      {
        home.packages = with pkgs; [
          # ... Add new packages here
          anki
          kdePackages.kdeconnect-kde
        ];
      }
    ];
  };
}
