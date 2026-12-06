{ config, pkgs, ... }:

{
	sops.secrets.nix-serve-private-key = {
		sopsFile = ./Secrets.yaml;
		owner = "root";
		group = "root";
		mode = "0400";
		restartUnits = [ "nix-serve.service" ];
	};

	services.nix-serve = {
		enable = true;
		package = pkgs.nix-serve-ng;
		openFirewall = true;
		secretKeyFile = config.sops.secrets.nix-serve-private-key.path;
	};

	# mDNS discovery
	services.avahi = {
		enable = true;
		openFirewall = true;
		publish = {
			enable = true;
			addresses = true;
		};
	};
}
