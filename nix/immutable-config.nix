# =====================================================
# =====================================================
# ========= THESE ARE UNLIKELY TO EVER CHANGE =========
# =====================================================
# =====================================================

{
  specialArgs,
  ...
}:

{
  # Enable flakes: run `sudo nix-rebuild switch` with this, then you'll be using
  # flakes
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Enable gnome-keyring secret vault. The password is like that on your home
  # laptop (e.i., child to shit).
  services.gnome.gnome-keyring.enable = true;

  # A fine-control privilege controller (needed to configure sway with
  # home-manager apparently).
  security.polkit.enable = true;

  # Bluetooth configuration
  services.blueman.enable = true;
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  # Sound config
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Enable the SSH server.
  services.openssh.enable = true;
  services.qemuGuest.enable = true;

  networking.hostName = specialArgs.setHostnameTo;
  networking.networkmanager.enable = true;

  # Use the GRUB 2 boot loader.
  boot.loader.grub.enable = true;
  boot.loader.grub.device = specialArgs.bootloaderDevice;
  boot.loader.efi.canTouchEfiVariables = specialArgs.supportEfi;
  boot.loader.grub.useOSProber = specialArgs.supportEfi;
  boot.loader.grub.efiSupport = specialArgs.supportEfi;
  # Limit the number of generations to keep
  boot.loader.systemd-boot.configurationLimit = 50;

  time.timeZone = "Europe/London";
  services.xserver.xkb.layout = "us";
  services.xserver.xkb.options = "compose:sclk"; # Fallback in case Sway's config doesn't work
  services.printing.enable = true;

  i18n.defaultLocale = "en_GB.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_GB.UTF-8";
    LC_IDENTIFICATION = "en_GB.UTF-8";
    LC_MEASUREMENT = "en_GB.UTF-8";
    LC_MONETARY = "en_GB.UTF-8";
    LC_NAME = "en_GB.UTF-8";
    LC_NUMERIC = "en_GB.UTF-8";
    LC_PAPER = "en_GB.UTF-8";
    LC_TELEPHONE = "en_GB.UTF-8";
    LC_TIME = "en_GB.UTF-8";
  };

  # Allow using packages which aren't open source.
  nixpkgs.config.allowUnfree = true;  

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.05"; # Did you read the comment?
}
