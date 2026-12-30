{ inputs, pkgs, ... }:

{
	imports = [
		inputs.chaotic.nixosModules.default
	];

	boot = {
		kernelPackages = pkgs.linuxPackages_cachyos;
		kernelModules = [ "kvm-intel" ];
		kernelParams = [ "nowatchdog" "split_lock_detect=off" ];
		initrd.availableKernelModules = [ "xhci_pci" "ahci" "nvme" "usbhid" "uas" "sd_mod" ];
		kernel.sysctl = {
			"vm.swappiness" = 10;
			"vm.max_map_count" = 2147483642;
		};
		extraModulePackages = [];
	};

	powerManagement.cpuFreqGovernor = "performance";
}
