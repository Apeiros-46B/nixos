{ ... }:

{
	boot = {
		kernelModules = [ "kvm-intel" ];
		extraModulePackages = [];
		initrd.kernelModules = [];
		initrd.availableKernelModules = [
			"xhci_pci"
			"ahci"
			"usbhid"
			"uas"
			"sd_mod"
		];
	};
}
