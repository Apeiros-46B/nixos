{ ... }:

{
	# TODO: bring back the dev user but not as a config editor
	# also allow ssh into it

	# users.users.${globals.devUser} = {
	# 	isNormalUser = true;
	# 	homeMode = "0700";
	# 	hashedPassword = "!";
	# };
	#
	# environment.shellAliases = {
	# 	dev = "${config.security.wrapperDir}/sudo -iu ${globals.devUser}";
	# };
}
