{ inputs, config, lib, globals, ... }:

let
	jellyfinPort = 8096;
	komgaPort = 25600;

	quiPort = 5252;

	# bazarrPort = 6767;
	# seerrPort = 5055;

	# makeArrBasic = port: {
		# enable = true;
		# openFirewall = true;
		# inherit port;
	# };
	# makeQbSettingsSync = extraFields: {
		# settings-sync.downloadClients = [{
			# enable = true;
			# name = "qBittorrent";
			# implementation = "QBittorrent";
			# fields = {
				# host = "192.156.15.1";
				# port = 8085;
				# useSsl = false;
			# } // extraFields;
		# }];
	# };
	# makeArr = port: extraFields: (makeArrBasic port) // (makeQbSettingsSync extraFields);
in {
	imports = [
		inputs.nixarr.nixosModules.default
		#./wg-patch.nix # this breaks proton vpn for some strange reason
	];

	sops.secrets.wireguard-config = {
		sopsFile = ./Secrets.yaml;
		owner = "root";
		group = "root";
		mode = "0400";
	};

	# uses the same media group already configured by storage/default.nix
	nixarr = {
		enable = true;
		mediaDir = "/mnt/media";
		stateDir = "/var/lib/nixarr";

		exporters.enable = true;
		vpn = {
			enable = true;
			exposeOnLAN = false; # prevent duplicate
			accessibleFrom = [
				globals.net.lanRange
				globals.net.tsRange
			];
			#vpnTestService.enable = true;
			wgConf = config.sops.secrets.wireguard-config.path;
		};
	};

	# {{{ media servers
	my.services.rproxy.routes."vid.ts.apeiros.xyz".port = jellyfinPort;
	my.services.rproxy.routes."books.ts.apeiros.xyz".port = komgaPort;

	nixarr = {
		jellyfin = {
			enable = true;
			openFirewall = true;
			port = jellyfinPort;
		};
		komga = {
			enable = true;
			openFirewall = true;
		};
	};
	users.users.jellyfin.extraGroups = [ "video" "render" ];

	# will NOT work if komga is in vpn, 25600 is hardcoded upstream
	services.komga.settings.server.port = lib.mkForce komgaPort;
	# }}}

	# {{{ downloading
	my.services.rproxy.routes."qb.ts.apeiros.xyz".port = quiPort;

	# SETUP: first-time need to point qui to qb, use vpn bridge addr 192.168.15.1:8085
	# see https://nixarr.com/wiki/examples/example-4/
	nixarr.qbittorrent = {
		enable = true;
		vpn.enable = true;
		openFirewall = true;

		peerPort = 50000;
		webuiPort = quiPort;

		# disable DHT/PeX for private trackers
		# privateTrackers.disableDhtPex = true;
		# TODO: there are probably some other options to enable if using private tracker

		# https://github.com/qbittorrent/qBittorrent/wiki/Explanation-of-Options-in-qBittorrent
		extraConfig = {
			BitTorrent = {
			};
		};
	};
	# }}}

	# {{{ TODO
	# my.services.rproxy.routes = {
		# "bazarr.ts.apeiros.xyz".port = bazarrPort;
		# "seerr.ts.apeiros.xyz".port = seerrPort;
	# }

	# nixarr = {
		# bazarr = (makeArrBasic bazarrPort) // {
			# settings-sync = {
				# radarr.enable = true;
				# sonarr.enable = true;
			# };
		# };
		# radarr.enable = true;
		# sonarr.enable = true;
		# jellyseerr.enable = true;

		# seerr = makeArrCfg;
	# };
	# }}}
}
