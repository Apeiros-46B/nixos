{ ... }:

{
	fileSystems."/" = {
		device = "/dev/disk/by-uuid/be20486b-c030-4da4-8b1b-2acf109c2c03";
		fsType = "ext4";
	};

	fileSystems."/boot" = {
		device = "/dev/disk/by-uuid/12CE-A600";
		fsType = "vfat";
		options = [ "fmask=0077" "dmask=0077" ];
	};

	swapDevices = [{
		device = "/dev/disk/by-uuid/84711563-eb29-4a2b-98ad-752aebfaf030";
	}];
}
