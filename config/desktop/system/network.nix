{ globals, ... }:

{
	networking.networkmanager = {
		enable = true;
		insertNameservers = globals.net.publicNameservers;
	};

	users.users.${globals.user}.extraGroups = [ "networkmanager" ];
}
