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

	environment.systemPackages = [
		(pkgs.writeShellApplication {
			name = "reboot_to_windows";
			runtimeInputs = [ pkgs.efibootmgr pkgs.gnused pkgs.systemd ];
			text = ''
				if (( EUID != 0 )); then
					echo 'not root' >&2
					exit 1
				fi

				windows_entry=$(efibootmgr | sed -nE 's/^Boot([[:xdigit:]]{4})\*[[:blank:]]+Windows Boot Manager(\t.*)?$/\1/p')
				if [[ ! $windows_entry =~ ^[[:xdigit:]]{4}$ ]]; then
					echo 'more than one Windows Boot Manager' >&2
					exit 1
				fi

				efibootmgr --quiet --bootnext "$windows_entry"
				SYSTEMCTL_SKIP_AUTO_KEXEC=1 SYSTEMCTL_SKIP_AUTO_SOFT_REBOOT=1 systemctl reboot
			'';
		})
	];
}
