inputs:

let
	lib = inputs.nixpkgs.lib;

	hosts = import ./hosts.nix;
	nixosConfigurations = lib.mapAttrs (hostname: host: mkHost hostname host) hosts;

	hostIps = lib.mapAttrs (_: host: {
		lan = host.lanIp or null;
		ts = host.tsIp;
	}) hosts;

	# see modules/rproxy.nix
	rproxyBackends = lib.mapAttrs (_: host: {
		address = host.config.my.services.rproxy.backendAddress;
		inherit (host.config.my.services.rproxy) routes;
	}) nixosConfigurations;

	mkHost = hostname: { type, theme, system, stateVersion, ... }: lib.nixosSystem {
		inherit system;
		specialArgs = lib.attrsets.recursiveUpdate
			(import ../config/util { inherit inputs hostname type; })
			{
				inherit inputs system rproxyBackends hostIps;
				theme = import (../config/themes + ("/" + theme) + ".nix");
			};
		modules = [
			../modules
			../config/common           # common config
			(../config + ("/" + type)) # type-specific config
			(./. + ("/" + hostname))   # host-specific config
			{
				system.stateVersion  = stateVersion;
				hm.home.stateVersion = stateVersion;
			}
		];
	};
in {
	inherit nixosConfigurations;
	homeConfigurations = lib.mapAttrs (_: v: v.config.hm.home) nixosConfigurations;
}
