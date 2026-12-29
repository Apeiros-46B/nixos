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
		"/"     = { device = "hephaestus/root"; fsType = "zfs"; };
		"/nix"  = { device = "hephaestus/nix";  fsType = "zfs"; };
		"/var"  = { device = "hephaestus/var";  fsType = "zfs"; };
		"/home" = { device = "hephaestus/home"; fsType = "zfs"; };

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
