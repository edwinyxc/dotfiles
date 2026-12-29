HOST ?=

.PHONY: check build switch wsl framework framework-minimal farmz

check:
	sudo nix flake check --no-build --no-update-lock-file

build:
	@test -n "$(HOST)" || { echo "Choose HOST=wsl, FW-i11, farmz or a -full profile"; exit 1; }
	sudo nixos-rebuild build --flake .#$(HOST) --no-link

switch:
	@test -n "$(HOST)" || { echo "Choose HOST=wsl, FW-i11, farmz or a -full profile"; exit 1; }
	sudo nixos-rebuild switch --flake .#$(HOST)

wsl:
	$(MAKE) switch HOST=wsl

framework:
	$(MAKE) switch HOST=FW-i11-full

framework-minimal:
	$(MAKE) switch HOST=FW-i11

farmz:
	$(MAKE) switch HOST=farmz
