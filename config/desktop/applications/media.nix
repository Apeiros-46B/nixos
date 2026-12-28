{ pkgs, ... }:

{
	xdg.mime.defaultApplications = {
		"image/jpeg" = "imv.desktop";
		"image/apng" = "imv.desktop";
		"image/png"  = "imv.desktop";
		"image/gif"  = "imv.desktop";
	};

	hm.home.packages = with pkgs; [
		(nicotine-plus.overrideAttrs (oldAttrs: {
			version = "unstable-2026-08-29-3773374";
			src = fetchFromGitHub {
				owner = "nicotine-plus";
				repo = "nicotine-plus";
				rev = "377337407872bb0843bb9966e4bb76b6dfd59c1c";
				hash = "sha256-UEed0EJuoXRemVTgRuO7wuxd7vHV8hKeisL6Wfi8m6o=";
			};
		}))
		(quodlibet-full.overrideAttrs (oldAttrs: {
			version = "patched-2026-12-21-5c4c3a5";
			src = fetchFromGitHub {
				owner = "Apeiros-46B";
				repo = "quodlibet";
				rev = "5c4c3a5ac85f18d447f46da1331063e08674e975";
				hash = "sha256-l8xDoDw5s6Y+Jze1zPftIZ7m9Jfh/QKa7xek8XDtHeM=";
			};
			postInstall = "ln -s quodlibet-cmd $out/bin/quodlibet";
		}))
		picard

		imv

		yt-dlp
		ffmpeg
		playerctl
	];

	hm.programs.mpv = {
		enable = true;
		scripts = with pkgs; [
			mpvScripts.uosc
			mpvScripts.mpris
			mpvScripts.thumbfast
			mpvScripts.sponsorblock
			mpvScripts.cutter
		];
	};
}
