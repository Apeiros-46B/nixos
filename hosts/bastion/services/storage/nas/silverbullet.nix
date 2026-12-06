{ pkgs, ... }:

let
	port = 5000;
	sbPkg = pkgs.silverbullet.overrideAttrs (_: _: rec {
		version = "2.12.0";
		src = pkgs.fetchzip {
			url = "https://github.com/silverbulletmd/silverbullet/releases/download/${version}/silverbullet-server-linux-x86_64.zip";
			hash = "sha256-1DYIVg/ZpOuINrfr+9ymqT0w7CZ/msS20Zzf0w17Bgs=";
			stripRoot = false;
		};

		frontend = null;
		cargoDeps = null;
		preBuild = "";
		nativeBuildInputs = [ pkgs.autoPatchelfHook ];
		buildInputs = [ pkgs.stdenv.cc.cc.lib ];

		phases = [ "installPhase" "fixupPhase" "installCheckPhase" ];
		installPhase = ''
			runHook preInstall
			install -Dm755 $src/silverbullet $out/bin/silverbullet
			runHook postInstall
		'';
	});
in {
	# TODO: metrics
	my.services.rproxy.tsDomains."notes.ts.apeiros.xyz" = port;

	services.silverbullet = {
		enable = true;
		package = sbPkg;

		listenPort = port;
		listenAddress = "0.0.0.0";
		openFirewall = true;

		spaceDir = "/mnt/nas/notes";
	};

	systemd.services.silverbullet = {
		path = with pkgs; [ git chromium ];
		environment = {
			SB_CHROME_PATH = "${pkgs.chromium}/bin/chromium";
			SB_REMEMBER_ME_HOURS = "720"; # 30d
		};
	};
}
