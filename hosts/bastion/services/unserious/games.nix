{ ... }:

{
	networking.firewall = {
		allowedTCPPorts = [ 42420 25565 ];
		allowedUDPPorts = [ 42420 24454 ];
	};

	# minecraft prometheus exporter
	services.prometheus.scrapeConfigs = [
		{
			job_name = "minecraft";
			static_configs = [{
				targets = [ "localhost:25566" ];
			}];
		}
	];
}
