{ lib, globals, ... }:

{
	networking = {
		hostName = globals.hostname;
		useDHCP = lib.mkDefault true;
		firewall = {
			enable = true;
			checkReversePath = "loose";
		};
	};
}
