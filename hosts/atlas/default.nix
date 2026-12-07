# Thinkpad p15v gen 2
{ lib, ... }:

{
	imports = [
		./services
		./system
	];

	hardware.enableRedistributableFirmware = true;
	hardware.cpu.intel.updateMicrocode = lib.mkDefault true;

	# services.avahi = {
	# 	enable = true;
	# 	nssmdns4 = true;
	# 	openFirewall = true;
	# };

	nix.settings = {
		cores = 6;
		max-jobs = 2;
		# extra-substituters = [ "http://acropolis.local:5000?priority=10" ];
		# extra-trusted-public-keys = [ "acropolis-cache:vbyAUcErcSxbF0GHHD7LSfTCKLAg1exk0JeE/N/U1wU=" ];
	};
}
