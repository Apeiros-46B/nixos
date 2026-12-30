inputs:

let
	lib = inputs.nixpkgs.lib;

	hosts = import ./hosts.nix;
	servers = lib.filterAttrs (_: host: host.type == "server") hosts;
	hostDefns = lib.mapAttrs mkHost hosts;

	keys = lib.mapAttrs (hostname: host:
		let ips = lib.filter (ip: ip != null) [ (host.ip.lan or null) (host.ip.ts or null) ];
		in lib.mapAttrs (name: key:
			let sshFrom =
				if ips == [] then throw "key ${hostname}.${name} needs source IP for restriction"
				else "from=\"${lib.concatStringsSep "," ips}\" ${key}";
			in {
				raw = key;
				inherit sshFrom;
				sshRestrictFrom = "restrict,${sshFrom}";
			}
		) (host.keys or {})
	) hosts;

	nixosConfigurations = lib.mapAttrs (_: lib.nixosSystem) hostDefns;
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
				inherit inputs system hosts keys rproxyBackends;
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
			nodeSpecialArgs = lib.mapAttrs (hostname: _: hostDefns.${hostname}.specialArgs) servers;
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
		imports = hostDefns.${hostname}.modules;
		deployment.targetHost = host.ip.ts;
	}) servers);
}
