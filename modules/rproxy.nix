{ config, lib, globals, rproxyBackends, ... }:

let
	cfg = config.my.services.rproxy;

	addBackendAddress = address: _domain: route: route // { inherit address; };

	readUpstreamRoutes = hostname:
		let backend = rproxyBackends.${hostname};
		in
		assert lib.assertMsg (backend.address != null)
			"Set my.services.rproxy.backendAddress on ${hostname} before importing its routes.";
		lib.mapAttrs (addBackendAddress backend.address) backend.routes;

	requireSingleRoute = domain: defns:
		assert lib.assertMsg (builtins.length defns == 1)
			"Multiple reverse proxy routes are defined for ${domain}.";
		builtins.head defns;

	localRoutes = lib.mapAttrs (addBackendAddress "127.0.0.1") cfg.routes;
	upstreamRoutes = map readUpstreamRoutes cfg.upstreamHosts;
	routes = lib.zipAttrsWith requireSingleRoute ([ localRoutes ] ++ upstreamRoutes);

	mkLocation = route: location:
		if location.return != null then { inherit (location) return; } else {
			proxyPass = "http://${route.address}:${toString route.port}${location.path}";
			proxyWebsockets = true;
			extraConfig = ''
				proxy_buffering off;
				client_max_body_size 0;
				proxy_set_header X-Real-IP $remote_addr;
				proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
			'';
		};

	tailnetAccess = ''
		allow ${globals.net.tsRange};
		allow ${globals.net.tsRange6};
		deny all;
	'';
in {
	options.my.services.rproxy = with lib; {
		enable = mkEnableOption "nginx ingress for reverse proxy routes";

		backendAddress = mkOption {
			type = types.nullOr types.nonEmptyStr;
			default = null;
			description = "In a non-ingress host config, set to its own IP reachable from ingress";
		};

		upstreamHosts = mkOption {
			type = types.listOf types.str;
			default = [];
			description = "Names of hosts whose routes this ingress should serve";
		};

		tailnetVhosts = mkOption {
			type = types.listOf types.str;
			default = [];
			description = "Tailnet-only nginx virtual hosts declared outside the rproxy routes";
		};

		routes = mkOption {
			type = types.attrsOf (types.submodule {
				options = {
					port = mkOption {
						type = types.port;
						description = "HTTP port of the backend service.";
					};
					public = mkEnableOption "Non-Tailscale access to this route?";

					locations = mkOption {
						type = types.attrsOf (types.submodule {
							options = {
								path = mkOption {
									type = types.str;
									default = "";
									description = "Override the request path sent to the backend";
								};
								return = mkOption {
									type = types.nullOr types.str;
									default = null;
									description = "Return this nginx response without contacting the backend";
								};
							};
						});
						default = { "/" = {}; };
						description = "Nginx location patterns served by this route";
					};
				};
			});

			default = {};
			description = "Routes for this host's services (keyed by domain name)";
		};
	};

	config = lib.mkIf cfg.enable {
		networking.firewall.allowedTCPPorts = [ 80 443 ];

		# see https://nixos.wiki/wiki/Nginx#Hardened_setup_with_TLS_and_HSTS_preloading
		services.nginx = {
			enable = true;
			enableReload = true;

			recommendedGzipSettings  = true;
			recommendedOptimisation  = true;
			recommendedProxySettings = true;
			recommendedTlsSettings   = true;

			# only allow PFS-enabled ciphers with AES256
			sslCiphers = "AES256+EECDH:AES256+EDH:!aNULL";

			appendHttpConfig = ''
				map $scheme $hsts_header {
					https "max-age=31536000; includeSubdomains; preload";
				}
				add_header Strict-Transport-Security $hsts_header;
				add_header 'Referrer-Policy' 'origin-when-cross-origin';
				add_header X-Frame-Options SAMEORIGIN;
				add_header X-Content-Type-Options nosniff;
			'';

			virtualHosts = lib.mkMerge [
				(lib.mapAttrs (_: route: {
					useACMEHost = if route.public then globals.net.pubDomain else globals.net.tsDomain;
					forceSSL = true;
					extraConfig = lib.optionalString (!route.public) tailnetAccess;
					locations = lib.mapAttrs (_: mkLocation route) route.locations;
				}) routes)
				(lib.genAttrs cfg.tailnetVhosts (_: { extraConfig = tailnetAccess; }))
			];
		};
	};
}
