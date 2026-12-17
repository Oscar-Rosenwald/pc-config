# This config file is called by a util function which passes to it all the
# arguments. The util function is called by the nixos configuration flake,
# which calls the util function repeatedly, once for every hostname defined
# in the config flake (i.e., my config repository) under the hardware
# attribute.
#
# - specialArgs:
#     - hardwareConfigurationFile: path to the hardware configuration file
#       Dependent on the host we're using.

{
  config,
  specialArgs,
  pkgs,
  ... # other options are: lib, inputs, and options
}: 

{
  imports = [
    specialArgs.hardwareConfigurationFile
    ./immutable-config.nix # Stuff which changes very rarely
    ./users.nix # User configuration
    ./wayland.nix # Display manager and window manger configs
  ];

  # Which packages to install system-wide
  # You can use https://search.nixos.org/ to find more packages (and options).
  environment.systemPackages = with pkgs; [
    # Command line and OS utilities
    wget
    carapace # All-in-one command-line completion
    zip
    unzip
    dnsutils
    file
    which
    killall
    gnumake # Makefile
    lsof
    gnutls
    gcc

    # Applications and tools
    flameshot           # Screenshots
    glow                # markdown highlighting in terminal
    gopls               # Go's LSP server
    typst               # Exporting text to PDFs (not latex)
    kdePackages.okular  # Viewing PDFs
    slack
    vim
    git
    gimp
    inkscape
    sqlite
    emacs

    # App replacements
    just                # Better make
    nix-output-monitor  # "nom" is like "nix" but better output
    tree                # Tree-like view of the file structure
    bat                 # Better cat
    eza                 # Better ls
    fzf                 # Fuzzy finder
    nnn                 # terminal file manager
    nushell             # Better Bash
    jujutsu             # Git command-line frontend

    # Rust
    rustc           # Rust's compiler
    cargo           # Rust's package manager
    clippy          # Rust's linter
    rust-analyzer   # Rust's LSP server
    rustfmt         # rust formatter tool

    # Spelling tools and dictionaries
    ispell                  # Checks individual words against dictionaries
    hunspell                # Used for multiple languages at once
    hunspellDicts.en_GB-ise # British
    hunspellDicts.nb-no     # Bokmål
    hunspellDicts.cs_CZ     # Czech

    # Wayland + Sway
    waybar          # Sway status bar
    wofi            # App launcher
    wl-clipboard    # Clipboard for Wayland
    foot            # Sway terminal
    fuzzel          # App launcher

    # Browsers and the internet
    firefox 
    vivaldi
    google-chrome
    ferdium # All-in-one messaging app
  ];
}
