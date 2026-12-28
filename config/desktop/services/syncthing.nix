{ globals, ... }:

{
	my.services.syncthing.enable = true;

	services.syncthing = {
		user = globals.user;
		dataDir = "${globals.dir.pub}";
		configDir = "${globals.dir.cfg}/syncthing";
	};
}
