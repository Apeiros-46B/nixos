# TODO: this can be cleaner, just return attrset where hostname = { type = ..., ... }
mkHost:

[
	(mkHost "acropolis" {
		type = "desktop";
		theme = "everforest";
		system = "x86_64-linux";
		stateVersion = "24.05";
	})
	(mkHost "atlas" {
		type = "desktop";
		theme = "elysium";
		system = "x86_64-linux";
		stateVersion = "23.11";
	})
	(mkHost "bastion" {
		type = "server";
		theme = "everforest";
		system = "x86_64-linux";
		stateVersion = "24.05";
	})
	(mkHost "mnemosyne" {
		type = "server";
		theme = "elysium";
		system = "x86_64-linux";
		stateVersion = "26.11";
	})
	(mkHost "hephaestus" {
		type = "server";
		theme = "everforest";
		system = "x86_64-linux";
		stateVersion = "26.11";
	})
	(mkHost "talos" {
		type = "server";
		theme = "everforest";
		system = "x86_64-linux";
		stateVersion = "26.11";
	})
]
