{ config, lib, pkgs, globals, ... }:

let
	port = 8001;
	pubDomain = "stats.${globals.net.pubDomain}";
	tsDomain = "stats.${globals.net.tsDomain}";
in {
	my.services.rproxy.routes = {
		${pubDomain} = {
			inherit port;
			public = true;
			locations = {
				"/".return = "404";
				"= /assets/main.js".path = "/js/script.outbound-links.js";
				"= /main".path = "/api/event";
			};
		};
		${tsDomain}.port = port;
	};

	sops.secrets.plausible-secret-keybase = {
		sopsFile = ./Secrets.yaml;
		owner = "root"; # loaded by systemd LoadCredential
		group = "root";
		mode = "0400";
		restartUnits = [ "plausible.service" ];
	};

	# TODO: this uses way too much CPU and also logs accumulate quickly
	services.clickhouse.package = lib.mkForce pkgs.clickhouse;
	services.plausible = {
		enable = true;
		server = {
			port = port;
			listenAddress = "127.0.0.1";
			baseUrl = "https://${tsDomain}"; # fixes dashboard cross-origin issues
			disableRegistration = true;
			secretKeybaseFile = config.sops.secrets.plausible-secret-keybase.path;
		};
	};
}
