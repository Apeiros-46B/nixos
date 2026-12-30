{ config, lib, globals, keys, ... }:

{
	imports = [ ./system ];

	users.users.${globals.user}.openssh.authorizedKeys.keys = [
		keys.atlas.mnemosyne.sshFrom
	];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
