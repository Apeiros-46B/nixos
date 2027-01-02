{ lib, hosts, ... }:

{
	imports = [
		./navidrome.nix
		./nixarr.nix
	];

	users.groups.media = {
		members = [ "syncthing" "sidechain" "navidrome" ];
	};
	users.groups.syncthing.members = [ "sidechain" ];
	my.services.syncthing.enable = true;

	services.syncthing.settings.devices = {
		acropolis = {
			id = hosts.acropolis.stId;
			addresses = [ "dynamic" "tcp://${hosts.acropolis.ip.ts}:22000" ];
		};
		atlas = {
			id = hosts.atlas.stId;
			compression = "always";
			addresses = [ "dynamic" "tcp://${hosts.atlas.ip.ts}:22000" ];
		};
	};

	# keep media svcs off of root fs if mnt fails
	systemd.services = lib.genAttrs [
		"komga" "jellyfin" "qbittorrent" "qui" "syncthing" "sidechain" "navidrome"
	] (name: {
		serviceConfig = lib.optionalAttrs (name == "syncthing") { UMask = "0027"; };
		unitConfig.RequiresMountsFor = [ "/mnt/media" ];
	});
}
