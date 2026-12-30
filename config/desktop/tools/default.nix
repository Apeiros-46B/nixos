{ inputs, system, ... }:

{
	imports = [
		./filemgr.nix
		./launchers.nix
		./remote.nix
		./screencap.nix
		./terminals.nix
		./qmk.nix
	];

	environment.systemPackages = [
		inputs.colmena.packages.${system}.colmena
	];
}
