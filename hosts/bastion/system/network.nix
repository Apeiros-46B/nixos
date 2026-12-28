{ lib, ... }:

{
	networking = {
		useDHCP = true;
		nameservers = [
			"1.1.1.1"
			"1.0.0.1"
			"8.8.8.8"
			"192.168.1.254"
		];
	};
}
