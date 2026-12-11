alias b := build

# Rebuild the OS
build:
	sudo nixos-rebuild switch
