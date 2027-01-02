{ pkgs, ... }:

{
	environment.systemPackages = with pkgs; [
		vimv
		file
		tree
		zip
		unzip
		pv

		killall
		btop

		util-linux
		pciutils
		inotify-tools
	];
}
