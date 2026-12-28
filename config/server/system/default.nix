{ config, ... }:

{
	# for editing nix config without root
	users.users.config = {
		isNormalUser = true;
		homeMode = "0700";
		hashedPassword = "!";
	};
	environment.shellAliases = {
		config = "${config.security.wrapperDir}/sudo -iu config";
	};
	services.openssh.settings.DenyUsers = [ "config" ];
}
