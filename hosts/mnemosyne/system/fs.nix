{ ... }:

{
	networking.hostId = "0dfd1864";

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
		"/"     = { device = "mnemosyne/root"; fsType = "zfs"; };
		"/nix"  = { device = "mnemosyne/nix";  fsType = "zfs"; };
		"/var"  = { device = "mnemosyne/var";  fsType = "zfs"; };
		"/home" = { device = "mnemosyne/home"; fsType = "zfs"; };

		"/mnt/media" = { device = "mnemosyne/media";  fsType = "zfs"; };

		"/boot" = {
			device = "/dev/disk/by-uuid/67C0-CCC0";
			fsType = "vfat";
			options = [ "fmask=0022" "dmask=0022" ];
		};
	};

  swapDevices = [
		{ device = "/dev/disk/by-uuid/5a266531-152b-4316-abeb-e8d7fe858b3a"; }
	];
}
