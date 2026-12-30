{
	acropolis = {
		type = "desktop";
		theme = "everforest";
		lanIp = "192.168.1.128";
		tsIp = "100.91.81.53";
		system = "x86_64-linux";
		stateVersion = "24.05";
	};
	atlas = {
		type = "desktop";
		theme = "elysium";
		tsIp = "100.75.158.42";
		system = "x86_64-linux";
		stateVersion = "23.11";
	};
	bastion = {
		type = "server";
		theme = "everforest";
		lanIp = "192.168.1.64"; # TODO: temporary, will be taken offline soon
		tsIp = "100.116.217.40";
		system = "x86_64-linux";
		stateVersion = "24.05";
	};
	hephaestus = {
		type = "server";
		theme = "everforest";
		lanIp = "192.168.1.64"; # TODO: will be replacing bastion
		tsIp = "100.70.85.79";
		system = "x86_64-linux";
		stateVersion = "26.11";
	};
	talos = {
		type = "server";
		theme = "everforest";
		lanIp = "192.168.1.72";
		tsIp = "100.79.216.18";
		system = "x86_64-linux";
		stateVersion = "26.11";
	};
	mnemosyne = {
		type = "server";
		theme = "elysium";
		lanIp = "192.168.1.80";
		tsIp = "100.107.77.23";
		system = "x86_64-linux";
		stateVersion = "26.11";
	};
}
