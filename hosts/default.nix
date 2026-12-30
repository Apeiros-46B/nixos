inputs:

let
	lib = inputs.nixpkgs.lib;

	hosts = import ./hosts.nix;
	servers = lib.filterAttrs (_: host: host.type == "server") hosts;
	hostDefinitions = lib.mapAttrs mkHost hosts;
	nixosConfigurations = lib.mapAttrs (_: lib.nixosSystem) hostDefinitions;
	homeConfigurations = lib.mapAttrs (_: v: v.config.hm.home) nixosConfigurations;
	colmenaSystem = hosts.acropolis.system;

	# see modules/rproxy.nix
	rproxyBackends = lib.mapAttrs (_: host: {
		address = host.config.my.services.rproxy.backendAddress;
		inherit (host.config.my.services.rproxy) routes;
	}) nixosConfigurations;

	mkHost = hostname: { type, theme, system, stateVersion, ... }: {
		inherit system;
		specialArgs = lib.attrsets.recursiveUpdate
			(import ../config/util { inherit inputs hostname type; })
			{
				inherit inputs system hosts rproxyBackends;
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
	inherit nixosConfigurations homeConfigurations;

	colmenaHive = inputs.colmena.lib.makeHive ({
		meta = {
			nixpkgs = (import inputs.nixpkgs {
				system = colmenaSystem;
				config = {};
				overlays = [];
			}) // { inherit lib; };
			allowApplyAll = false;
			nodeSpecialArgs = lib.mapAttrs (hostname: _: hostDefinitions.${hostname}.specialArgs) servers;
		};
		defaults = {
			# Colmena evaluates modules directly. nixosSystem sets this for flake builds.
			nixpkgs.flake.source = inputs.nixpkgs.outPath;
			deployment = {
				targetUser = "deploy";
				privilegeEscalationCommand = [ "sudo" "-n" "-H" "--" ];
				sshOptions = [ "-o" "IdentitiesOnly=yes" "-i" "%d/.ssh/colmena-deploy" ];
				tags = [ "server" ];
			};
		};
	} // lib.mapAttrs (hostname: host: {
		imports = hostDefinitions.${hostname}.modules;
		deployment.targetHost = host.tsIp;
	}) servers);
}
