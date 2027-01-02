# DECO*27 mentioned
{ config, pkgs, globals, hosts, ... }:

let
	grafanaPort = 3000;
	grafanaDomain = "obs.${globals.net.tsDomain}";
	prometheusPort = 9090;
	prometheusDomain = "prom.${globals.net.tsDomain}";
	nodeExporterPort = 9100;
	zfsExporterPort = 9101;

	targets = port: map (name: "${hosts.${name}.ip.lan}:${toString port}") [
		"talos" "hephaestus" "mnemosyne"
	];
in {
	my.services.rproxy.routes = {
		${grafanaDomain}.port = grafanaPort;
		${prometheusDomain}.port = prometheusPort;
	};

	sops.secrets.grafana-secret-key = {
		sopsFile = ./Secrets.yaml;
		owner = "grafana";
		group = "grafana";
		mode = "0400";
	};

	services.grafana = {
		enable = true;
		declarativePlugins = with pkgs.grafanaPlugins; [ prometheus yesoreyeram-infinity-datasource ];
		settings = {
			security.secret_key = "$__file{${config.sops.secrets.grafana-secret-key.path}}";
			auth = {
				login_maximum_inactive_lifetime_duration = "14d";
				login_maximum_lifetime_duration = "30d";
				token_rotation_interval_minutes = 720;
			};
			server = {
				http_addr = "0.0.0.0";
				http_port = grafanaPort;
				root_url = "https://${grafanaDomain}/";
				domain = grafanaDomain;
				enforce_domain = false;
				enable_gzip = true;
			};
			analytics.reporting_enabled = false;
		};
		provision = {
			enable = true;
			datasources.settings.deleteDatasources = [{ orgId = 1; name = "Infinity"; }];
			datasources.settings.datasources = [
				{
					name = "Prometheus";
					type = "prometheus";
					uid = "PBFA97CFB590B2093"; # TODO: there has to be a way to rename this...
					url = "http://127.0.0.1:${toString prometheusPort}";
					isDefault = true;
					editable = false;
				}
				{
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
				}
			];
		};
	};

	sops.secrets.vultr-api-key = {
		sopsFile = ./Secrets.yaml;
		owner = "grafana";
		group = "grafana";
		mode = "0400";
		restartUnits = [ "grafana.service" ];
	};

	sops.secrets.navidrome-metrics-password = {
		sopsFile = ./Secrets.yaml;
		owner = "prometheus";
		group = "prometheus";
		mode = "0400";
		restartUnits = [ "prometheus.service" ];
	};

	services.prometheus = {
		enable = true;
		port = prometheusPort;
		globalConfig.scrape_interval = "60s";
		scrapeConfigs = [
			{
				job_name = "node";
				static_configs = [{ targets = targets nodeExporterPort; }];
			}
			{
				job_name = "zfs";
				static_configs = [{ targets = targets zfsExporterPort; }];
			}
			# TODO: decouple this from immich config. see hosts/hephaestus/services/immich.nix
			{
				job_name = "immich_api";
				static_configs = [{
					targets = [ "${hosts.hephaestus.ip.ts}:2284" ];
				}];
			}
			{
				job_name = "immich_usrv";
				static_configs = [{
					targets = [ "${hosts.hephaestus.ip.ts}:2285" ];
				}];
			}
			# TODO: decouple this from navidrome config
			{
				job_name = "navidrome";
				basic_auth = {
					username = "navidrome";
					password_file = config.sops.secrets.navidrome-metrics-password.path;
				};
				static_configs = [{
					targets = [ "${hosts.mnemosyne.ip.ts}:4533" ];
				}];
			}
		];
	};
}
