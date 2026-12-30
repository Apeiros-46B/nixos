{ hosts, ... }:

let
	deploySourceIPs = [
		hosts.acropolis.lanIp
		hosts.acropolis.tsIp
	];
in {
	users.users.deploy = {
		isNormalUser = true;
		homeMode = "0700";
		hashedPassword = "!";
		openssh.authorizedKeys.keys = [
			"restrict,from=\"${builtins.concatStringsSep "," deploySourceIPs}\" ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGLPVPahlSwsrx8T1HGp3K9AumcDiUM237oQQSCkpn4K apeiros@acropolis"
		];
	};

	services.openssh.settings.AllowUsers = [ "deploy" ];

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
