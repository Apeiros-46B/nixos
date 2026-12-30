{ config, inputs, system, ... }:

{
	environment.systemPackages = [
		inputs.colmena.packages.${system}.colmena
	];

	sops.secrets.colmena-signing-key = {
		sopsFile = ./Secrets.yaml;
		owner = "root";
		group = "root";
		mode = "0400";
		restartUnits = [ "nix-daemon.service" ];
	};
	nix.settings.secret-key-files = [ config.sops.secrets.colmena-signing-key.path ];
}
