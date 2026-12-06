{ ... }:

{
	# TODO: samba at toplevel
	imports = [
		./copyparty.nix
		./restic.nix
		./syncthing.nix
		./nas
		./media
	];

	# restic can see everything, no need to add it here
	users.groups = {
		nas.members = [
			"root"
			"copyparty"
			"immich"
			"silverbullet"
			"shimmie"
			"syncthing"
		];
		media.members = [
			# TODO: reconcile with nixarr, this might not be necessary anymore
			"root"
			"copyparty"
			"syncthing"
			"sidechain"
			"navidrome"
		];
		copyparty.members = [ "immich" ]; # external libraries
		syncthing.members = [ "copyparty" "sidechain" ];
	};

	# dirs not listed here are owned by specific service modules
	systemd.tmpfiles.settings."10-storage" = {
		"/mnt/media".d = {
			user = "root";
			group = "media";
			mode = "0770";
		};
		"/mnt/media/music".d = {
			user = "syncthing";
			group = "media";
			mode = "2750";
		};

		# TODO: probably somehow pass these dir names to lower-level modules
		"/mnt/nas".d = {
			user = "root";
			group = "nas";
			mode = "0770";
		};
		"/mnt/nas/sync".d = {
			user = "syncthing";
			group = "syncthing";
			mode = "2770";
		};
		"/mnt/nas/notes".d = {
			user = "silverbullet";
			group = "copyparty";
			mode = "0750";
		};
		"/mnt/nas/annex".d = {
			user = "copyparty";
			group = "copyparty";
			mode = "0750";
		};
		"/mnt/nas/inbox".d = {
			user = "copyparty";
			group = "copyparty";
			mode = "0750";
		};
		"/mnt/nas/public".d = {
			user = "copyparty";
			group = "copyparty";
			mode = "0750";
		};
		"/mnt/nas/private".d = {
			user = "copyparty";
			group = "copyparty";
			mode = "0750";
		};
	};
}
