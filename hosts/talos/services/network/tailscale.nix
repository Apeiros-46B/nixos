# exit node
{ pkgs, ... }:

{
	services.tailscale = {
		useRoutingFeatures = "server";
		extraSetFlags = [ "--advertise-exit-node" ];
	};

	networking.firewall.checkReversePath = "loose";
	boot.kernel.sysctl = {
		"net.ipv4.ip_forward" = 1;
		"net.ipv6.conf.all.forwarding" = 1;
	};

	systemd.services.tailscale-udp-gro = {
		description = "Enable UDP GRO forwarding for Tailscale";

		wantedBy = [ "multi-user.target" ];
		wants = [ "network-online.target" ];
		after = [ "network-online.target" ];

		serviceConfig = {
			Type = "oneshot";
			RemainAfterExit = true;
			ExecStart = "${pkgs.ethtool}/bin/ethtool -K eno1 rx-udp-gro-forwarding on rx-gro-list off";
		};
	};
}
