{ config, lib, globals, ... }:

{
	imports = [ ./system ];

	users.users.${globals.user}.openssh.authorizedKeys.keys = [
		"ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILGdoJrpdzW8cywlhTSHcgYwWu+IfniPwoNMdNdrYH45 apeiros@atlas"
	];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
