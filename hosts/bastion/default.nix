# this is not technically a bastion host but who cares it sounds cool
{ lib, globals, keys, ... }:

{
	imports = [
		./services
		./system
	];

	users.users.${globals.user}.openssh.authorizedKeys.keys = [
		keys.atlas.bastion.sshFrom
		keys.acropolis.bastion.sshFrom
		"ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIL4v3e2QzbE7YIzRT1+jmldGlo1Lh94dl0DvlgCYLZfv apeiros@parthenon"
	];

	hardware.enableRedistributableFirmware = true;
	hardware.cpu.intel.updateMicrocode = lib.mkDefault true;
}
