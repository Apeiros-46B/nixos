{ config, pkgs, ... }:

{
	# still using the old key...
	sops.secrets.nix-serve-private-key-bastion = {
		sopsFile = ./Secrets.yaml;
		owner = "root";
		group = "root";
		mode = "0400";
		restartUnits = [ "nix-serve.service" ];
	};

	services.nix-serve = {
		enable = true;
		package = pkgs.nix-serve-ng;
		port = 10000;
		secretKeyFile = config.sops.secrets.nix-serve-private-key-bastion.path;
	};
}
