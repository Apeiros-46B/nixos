{ ... }:

{
	networking.hostId = "8a19a25f";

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
		"/"     = { device = "talos/root"; fsType = "zfs"; };
		"/nix"  = { device = "talos/nix";  fsType = "zfs"; };
		"/var"  = { device = "talos/var";  fsType = "zfs"; };
		"/home" = { device = "talos/home"; fsType = "zfs"; };

		"/mnt/notes" = { device = "talos/notes"; fsType = "zfs"; };
		"/mnt/booru" = { device = "talos/booru"; fsType = "zfs"; };

		"/boot" = {
			device = "/dev/disk/by-uuid/5D0D-050F";
			fsType = "vfat";
			options = [ "fmask=0022" "dmask=0022" ];
		};
	};

  swapDevices = [
		{ device = "/dev/disk/by-uuid/82a03521-1b28-4ec1-bc3e-75be8965c45b"; }
	];
}
