{ config, ... }:

{
	imports = [
		./acme.nix
		./tailscale.nix
	];

	sops.secrets.vultr-api-key = {
		sopsFile = ./Secrets.yaml;
		owner = "grafana";
		group = "grafana";
		mode = "0400";
		restartUnits = [ "grafana.service" ];
	};

	my.services.rproxy.enable = true;

	services.grafana.provision.datasources.settings.datasources = [{
		name = "Infinity - Vultr";
		type = "yesoreyeram-infinity-datasource";
		uid = "infinity-vultr";
		editable = false;
		jsonData = {
			allowedHosts = [ "https://api.vultr.com" ];
			httpHeaderName1 = "Authorization";
		};
		secureJsonData = {
			httpHeaderValue1 = "Bearer $__file{${config.sops.secrets.vultr-api-key.path}}";
		};
	}];
}
