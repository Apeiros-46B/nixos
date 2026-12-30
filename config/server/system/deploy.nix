{ keys, ... }:

{
	users.users.deploy = {
		isNormalUser = true;
		homeMode = "0700";
		hashedPassword = "!";
		openssh.authorizedKeys.keys = [ keys.acropolis.deploy.sshRestrictFrom ];
	};

	services.openssh.settings.AllowUsers = [ "deploy" ];
	nix.settings.extra-trusted-public-keys = [ keys.acropolis.colmenaSigning.raw ];

	security.sudo.extraRules = [{
		users = [ "deploy" ];
		runAs = "root";
		commands = [{ command = "ALL"; options = [ "NOPASSWD" ]; }];
	}];
}
