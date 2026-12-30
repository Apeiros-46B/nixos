{ config, keys, ... }:

{
	users.users.dev = {
		isNormalUser = true;
		homeMode = "0700";
		hashedPassword = "!";
		openssh.authorizedKeys.keys = [ keys.acropolis.hephaestus-dev.sshFrom ];
	};

	services.openssh.settings.AllowUsers = [ "dev" ];

	environment.shellAliases = {
		dev = "${config.security.wrapperDir}/sudo -iu dev";
	};
}
