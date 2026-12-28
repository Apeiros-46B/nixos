{ lib, pkgs, ... }:

let
	liblhdcv5 = pkgs.stdenv.mkDerivation (finalAttrs: {
		pname = "liblhdcv5";
		version = "0.1.1";
		src = pkgs.fetchFromGitHub {
			owner = "DBeidachazi";
			repo = "liblhdcv5";
			rev = "fe9bae1e212ec091ee0cef93781f2fe480ac1556";
			hash = "sha256-/QxxscRrm6aFB8PZPtwkrXzoQn51lJXcp7fA4UCtjso=";
		};
		cargoRoot = "aosp";
		cargoDeps = pkgs.rustPlatform.fetchCargoVendor {
			inherit (finalAttrs) pname version src cargoRoot;
			hash = "sha256-vnNZ6gTW5zWEPpegBEu/8Jt1edZKJ/PhPT0XI664Ub8=";
		};
		nativeBuildInputs = [ pkgs.cargo pkgs.rustc pkgs.rustPlatform.cargoSetupHook ];
		makeFlags = [ "PREFIX=$(out)" ];
		strictDeps = true;
	});

	pipewire = pkgs.pipewire.overrideAttrs (old: {
		version = "1.7.0-unstable-2026-12-18";
		src = pkgs.fetchFromGitHub {
			owner = "PipeWire";
			repo = "pipewire";
			rev = "6c5a49dd148c47013a8943d0b5b7fa2773d022d3";
			hash = "sha256-iZAC8ZgOiSLlQTGhwPSRakbfNUpHVWLTL3UhzrvFCYo=";
		};
		patches = builtins.filter (patch: builtins.elem (baseNameOf patch) [
			"0060-libjack-path.patch"
			"0070-installed-tests-path.patch"
		]) old.patches;
		buildInputs = old.buildInputs ++ [ liblhdcv5 pkgs.libplist ];
		mesonFlags = old.mesonFlags ++ [
			"-Dbluez5-codec-lhdc=enabled"
			"-Dbluez5-codec-ssc=disabled"
			"-Dsndio=disabled"
		];
	});

	# wp 0.5.21 cant config playback targets with this pw version
	wireplumber = (pkgs.wireplumber.override { inherit pipewire; }).overrideAttrs {
		version = "0.5.80-unstable";
		src = pkgs.fetchFromGitHub {
			owner = "PipeWire";
			repo = "wireplumber";
			rev = "fecf7e2cacb5e5ba55377ecb8aa0a3463b1e1425";
			hash = "sha256-Nx9BBujSFAurWu1fLJd7bk2XwYc2CEHBcEW8zzP2FfQ=";
		};
	};
in
{
	hardware.bluetooth = {
		enable = true;
		powerOnBoot = false;

		# fix keyboards
		settings.Input.ClassicBondedOnly = false;

		# report battery level to upower
		settings.General.Experimental = true;
	};

	services.blueman.enable = true;
	services.pipewire = {
		package = pipewire;
		wireplumber.package = wireplumber;
	};

	nixpkgs.overlays = lib.mkAfter [
		(final: prev: {
			helium = prev.helium.overrideAttrs (old: {
				# Helium loads PulseAudio at runtime and falls back to ALSA without it.
				preFixup = (old.preFixup or "") + ''
					gappsWrapperArgs+=(--prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ final.libpulseaudio ]})
				'';
			});
		})
	];

	hm.home.packages = [
		(with pkgs; writeShellScriptBin "blue" ''
			case "$1" in
				on)
					bluetooth on
					bluetoothctl power on
					bluetoothctl agent on
					exit 0
					;;
				off) bluetooth off; bluetoothctl power off; exit 0 ;;
				con) act="connect"    ;;
				dis) act="disconnect" ;;
				*)   exit 1 ;;
			esac
			[ "$2" ] || exit 1
			bluetoothctl "$act" "$(cat "$HOME/.config/bluetooth/$2")"
		'')
	];
}
