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
		commands = map (command: { inherit command; options = [ "NOPASSWD" ]; }) [
			"/run/current-system/sw/bin/nix-env ^--profile /nix/var/nix/profiles/system --set /nix/store/[a-z0-9]{32}-nixos-system-[^/[:space:]]+$"
			"^/nix/store/[a-z0-9]{32}-nixos-system-[^/[:space:]]+/bin/switch-to-configuration$ ^(switch|boot|test|dry-activate)$"
			# colmena checks profile links when replaceUnknownProfiles=false
			"/run/current-system/sw/bin/sh ^-c readlink -e /nix/var/nix/profiles/system [|][|] readlink -e /run/current-system$"
		];
	}];
}
