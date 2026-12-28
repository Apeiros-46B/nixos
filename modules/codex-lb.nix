# slop
{ config, inputs, lib, pkgs, ... }:

let
	cfg = config.my.services.codex-lb;
	pkg = inputs.codex-lb.packages.${pkgs.stdenv.hostPlatform.system}.default;
	stateDir = "/var/lib/codex-lb";
in
{
	options.my.services.codex-lb = {
		enable = lib.mkEnableOption "Codex load balancer and proxy";

		host = lib.mkOption {
			type = lib.types.str;
			default = "127.0.0.1";
			example = "0.0.0.0";
			description = "IP address on which codex-lb listens.";
		};

		port = lib.mkOption {
			type = lib.types.port;
			default = 2455;
			description = "TCP port on which codex-lb listens.";
		};

		openFirewall = lib.mkOption {
			type = lib.types.bool;
			default = false;
			description = "Whether to open the codex-lb port in the firewall.";
		};
	};

	config = lib.mkIf cfg.enable {
		users.users.codex-lb = {
			isSystemUser = true;
			group = "codex-lb";
			home = stateDir;
		};

		users.groups.codex-lb = { };

		systemd.services.codex-lb = {
			description = "Codex load balancer and proxy";
			wantedBy = [ "multi-user.target" ];
			wants = [ "network-online.target" ];
			after = [ "network-online.target" ];

			environment = {
				CODEX_LB_DATA_DIR = stateDir;
				PORT = toString cfg.port;
			};

			serviceConfig = {
				Type = "simple";

				User = "codex-lb";
				Group = "codex-lb";

				ExecStart = ''
					${lib.getExe pkg} \
						--host ${lib.escapeShellArg cfg.host} \
						--port ${toString cfg.port}
				'';

				StateDirectory = "codex-lb";
				StateDirectoryMode = "0700";
				WorkingDirectory = stateDir;

				Restart = "on-failure";
				RestartSec = "5s";

				# hardening
				UMask = "0077";
				NoNewPrivileges = true;
				PrivateTmp = true;
				PrivateDevices = true;
				ProtectSystem = "strict";
				ProtectHome = true;
				ProtectKernelTunables = true;
				ProtectKernelModules = true;
				ProtectKernelLogs = true;
				ProtectControlGroups = true;
				RestrictSUIDSGID = true;
				RestrictRealtime = true;
				RestrictNamespaces = true;
				LockPersonality = true;
				CapabilityBoundingSet = "";
				AmbientCapabilities = "";

				RestrictAddressFamilies = [
					"AF_UNIX"
					"AF_INET"
					"AF_INET6"
				];
			};
		};

		networking.firewall.allowedTCPPorts = lib.mkIf cfg.openFirewall [ cfg.port ];
	};
}
