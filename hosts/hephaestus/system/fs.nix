{ ... }:

{
	networking.hostId = "bcc9fd7d";

	boot = {
		supportedFilesystems = [ "zfs" ];
		initrd = {
			supportedFilesystems = [ "zfs" ];
			kernelModules = [ "zfs" ];
		};
		zfs = {
			forceImportAll = false;
			forceImportRoot = true;
		};
	};

	fileSystems = {
		# SSD
		"/"     = { device = "hephaestus/root"; fsType = "zfs"; };
		"/nix"  = { device = "hephaestus/nix";  fsType = "zfs"; };
		"/var"  = { device = "hephaestus/var";  fsType = "zfs"; };
		"/home" = { device = "hephaestus/home"; fsType = "zfs"; };

		# HDD
		"/mnt/pic" = { device = "hephaestus-data/pic"; fsType = "zfs"; };
		"/mnt/nas" = { device = "hephaestus-data/nas"; fsType = "zfs"; };

		# SSD
		"/mnt/pic/thumbs" = {
			device = "hephaestus/immich-thumbs";
			fsType = "zfs";
			depends = [ "/mnt/pic" ];
		};

		"/boot" = {
			device = "/dev/disk/by-uuid/15E6-63F0";
			fsType = "vfat";
			options = [ "fmask=0022" "dmask=0022" ];
		};
	};

  swapDevices = [
		{ device = "/dev/disk/by-uuid/fd846854-30f0-45de-871b-206f09b6604b"; }
	];
}
