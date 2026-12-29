{ config, globals, ... }:

{
	# # for editing nix config without root, and for server-side remote development
	# users.users.${globals.devUser} = {
	# 	isNormalUser = true;
	# 	homeMode = "0700";
	# 	hashedPassword = "!";
	# };
	#
	# sops = {
	# 	age.keyFile = "${config.users.users.${globals.devUser}.home}/.config/sops/age/keys.txt";
	# 	# wait for dev user's home filesystem before reading the key
	# 	useSystemdActivation = true;
	# };
	#
	# environment.shellAliases = {
	# 	dev = "${config.security.wrapperDir}/sudo -iu ${globals.devUser}";
	# };
	# services.openssh.settings.DenyUsers = [ globals.devUser ];
}
