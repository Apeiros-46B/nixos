{ hosts, ... }:

{
	imports = [
		./dev.nix
		./immich.nix
		./nix-serve.nix
	];

	my.services.rproxy.backendAddress = hosts.hephaestus.ip.lan;
}
