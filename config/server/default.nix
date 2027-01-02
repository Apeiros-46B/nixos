{ globals, hosts, lib, ... }:

{
	imports = [
		./services
		./system
	];

	# hephaestus nix cache
	nix.settings = lib.mkIf (globals.hostname != "hephaestus") {
		extra-substituters = [ "http://${hosts.hephaestus.ip.ts}:10000" ];
		extra-trusted-public-keys = [ "bastion-cache:fi1w71MCqr5RqKN2w1En01BFxaF20rJ1MvxDRTPAAzw=" ];
		fallback = true;
		connect-timeout = 3;
	};
}
