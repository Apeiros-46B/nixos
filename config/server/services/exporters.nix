{ lib, ... }:

let
	nodeExporterPort = 9100;
	zfsExporterPort = 9101;
in {
	services.prometheus.exporters.node = {
		enable = true;
		port = nodeExporterPort;
		# override nixarr's extra collectors on mnemosyne
		enabledCollectors = lib.mkForce [
			"cpu"
			"cpufreq"
			"loadavg"
			"stat"
			"meminfo"
			"diskstats"
			"filesystem"
			"zfs"
			"netdev"
			"netstat"
			"sockstat"
			"hwmon"
			"thermal_zone"
			"nvme"
			"pressure"
		];
		extraFlags = [
			"--collector.disable-defaults"
			"--collector.filesystem.mount-points-exclude=^/(dev|proc|sys)($|/)"
		];
	};

	services.prometheus.exporters.zfs = {
		enable = true;
		port = zfsExporterPort;
	};
}
