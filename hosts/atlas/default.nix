# Thinkpad p15v gen 2
{ lib, pkgs, ... }:

{
	imports = [
		./services
		./system
	];

	hardware.enableRedistributableFirmware = true;
	hardware.cpu.intel.updateMicrocode = lib.mkDefault true;

	# services.avahi = {
	# 	enable = true;
	# 	nssmdns4 = true;
	# 	openFirewall = true;
	# };

	nix.settings = {
		cores = 6;
		max-jobs = 2;
		# extra-substituters = [ "http://acropolis.local:5000?priority=10" ];
		# extra-trusted-public-keys = [ "acropolis-cache:vbyAUcErcSxbF0GHHD7LSfTCKLAg1exk0JeE/N/U1wU=" ];
	};

	# TODO: temporary, remove when sb server is up again
	hm.home.packages = let
			sbDesktopPkg = pkgs.appimageTools.wrapType2 rec {
				pname = "silverbullet-desktop";
				version = "3.0.1";

				src = pkgs.fetchurl {
						url = "https://release.silverbullet.md/electron/artifacts/${version}/linux/x64/SilverBullet-${version}-linux-x86_64.AppImage";
						hash = "sha256-bLKi9nct+kPajhgtWiiAX9J6OD8bPaAsFyuZiKlPF5g=";
				};

				meta = {
						description = "SilverBullet Desktop";
						homepage = "https://silverbullet.md/";
						license = pkgs.lib.licenses.unfree;
						platforms = [ "x86_64-linux" ];
						mainProgram = "silverbullet-desktop";
				};
			};
		in [
			sbDesktopPkg
			(pkgs.makeDesktopItem {
				name = "silverbullet-desktop";
				desktopName = "SilverBullet Desktop";
				exec = "${sbDesktopPkg}/bin/silverbullet-desktop";
				comment = "Markdown-based programmable personal knowledgebase";
				categories = [ "Office" "Utility" ];
				terminal = false;
			})
		];
}
