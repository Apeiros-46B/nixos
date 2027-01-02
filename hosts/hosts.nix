{
	acropolis = {
		type = "desktop";
		theme = "everforest";
		system = "x86_64-linux";
		stateVersion = "24.05";

		ip = {
			lan = "192.168.1.128";
			ts = "100.91.81.53";
		};
		keys = {
			colmenaSigning = "acropolis-colmena-1:sXbb70A1lxqG5m4uyGdDP/+Lja/vyKLGOzcrO+njHWc=";
			deploy = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGLPVPahlSwsrx8T1HGp3K9AumcDiUM237oQQSCkpn4K apeiros@acropolis";
			bastion = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINgFgJiX9CsXqJUJ9p7jVVleKYaOIOTHkppjbuIR9pMf apeiros@acropolis";

			mnemosyne = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILByHvR/MGEAB7jZaJNUiq2CZF+Iln2gpr/ImyYCFmws apeiros@acropolis";
			talos = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIF8ydiC1o0zmTiJOIpIoH0nHlKS5RPxf0DRiGF4OX8Zc apeiros@acropolis";
			hephaestus = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBWx4DzxEYXhiX+GO/03+0Qp3Ab9J5aeLqVWAVLPHw7p apeiros@acropolis";
			hephaestus-dev = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOy18F8kJaMUlT4GfxXHGQf07CqmedXdOtgGvcH6XZyV apeiros@acropolis";
		};

		stId = "K355HSY-FXG4ENF-UZ2Q3N2-IWBPBJN-4K5EV7W-IZK53QA-C7XXU52-STNEQQJ";
	};

	atlas = {
		type = "desktop";
		theme = "elysium";
		system = "x86_64-linux";
		stateVersion = "23.11";

		ip.ts = "100.75.158.42";
		keys = {
			bastion = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDJZmaaN5kFV74MHGGroN+hRqxMzmypm7iKz3njTkMCj apeiros@atlas";
			hephaestus = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHY+g0UiazFcLuP3SECx+U5PsIAJZ9Oa7EducKHOkqdV apeiros@atlas";
			mnemosyne = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILGdoJrpdzW8cywlhTSHcgYwWu+IfniPwoNMdNdrYH45 apeiros@atlas";
			talos = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKsoEzIJmxTKd+VW7EzDzlicSyqwZAe3zDZeWawPQomW apeiros@atlas";
		};

		stId = "XG3HCKD-YP3UNY6-FRU7PW4-YWY52E7-RMGMASW-HE4FZ56-2BIVX57-MGTI5AY";
	};

	# bastion = {
	# 	type = "server";
	# 	theme = "everforest";
	# 	system = "x86_64-linux";
	# 	stateVersion = "24.05";
	#
	# 	ip = {
	# 		lan = "192.168.1.64"; # TODO: temporary, will be taken offline soon
	# 		ts = "100.116.217.40";
	# 	};
	# };

	hephaestus = {
		type = "server";
		theme = "everforest";
		system = "x86_64-linux";
		stateVersion = "26.11";

		ip = {
			lan = "192.168.1.64"; # TODO: will be replacing bastion
			ts = "100.70.85.79";
		};
	};

	talos = {
		type = "server";
		theme = "everforest";
		system = "x86_64-linux";
		stateVersion = "26.11";

		ip = {
			lan = "192.168.1.72";
			ts = "100.79.216.18";
		};
	};

	mnemosyne = {
		type = "server";
		theme = "elysium";
		system = "x86_64-linux";
		stateVersion = "26.11";

		ip = {
			lan = "192.168.1.80";
			ts = "100.107.77.23";
		};
	};
}
