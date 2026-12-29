{ inputs, pkgs, globals, ... }:

{
	imports = [ inputs.sops-nix.nixosModules.sops ];

	environment.systemPackages = with pkgs; [
		sops
		age
		ssh-to-age
	];

	sops.age = {
		sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
		keyFile = globals.sopsKeyFile;
		generateKey = false;
	};
}
