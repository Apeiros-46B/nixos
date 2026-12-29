{ globals, ... }:

{
	networking.nameservers = globals.net.publicNameservers ++ [
		"192.168.1.254"
	];
}
