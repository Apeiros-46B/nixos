{ globals, hosts, keys, lib, ... }:

{
	imports = [
		./system
	];

	nix.settings = lib.mkIf (globals.hostname != "bastion") {
		extra-substituters = [ "http://${hosts.bastion.ip.ts}:10000" ];
		extra-trusted-public-keys = [ keys.bastion.nixCache.raw ];
	};
}
