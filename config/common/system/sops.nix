{ config, globals, inputs, pkgs, ... }:

let
	keyOwner = if globals.hostType == "server" then globals.devUser else globals.user;
in {
	imports = [
		inputs.sops-nix.nixosModules.sops
	];

	environment.systemPackages = with pkgs; [ sops age ssh-to-age ];

	sops.age = {
		sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
		keyFile = "${config.users.users.${keyOwner}.home}/.config/sops/age/keys.txt";
		generateKey = false;
	};
}
