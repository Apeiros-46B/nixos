{ ... }:

{
	boot = {
		kernelModules = [ "kvm-intel" ];
		extraModulePackages = [];
		initrd.kernelModules = [];
		initrd.availableKernelModules = [ "xhci_pci" "ehci_pci" "ahci" "uas" "sd_mod" ];
	};
}
