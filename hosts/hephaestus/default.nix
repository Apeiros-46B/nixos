{ config, lib, globals, ... }:

{
	imports = [ ./system ];

	users.users.${globals.user}.openssh.authorizedKeys.keys = [
		"ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHY+g0UiazFcLuP3SECx+U5PsIAJZ9Oa7EducKHOkqdV apeiros@atlas"
	];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
