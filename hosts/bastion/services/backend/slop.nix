{ pkgs, globals, ... }:

let port = 2455; in {
	environment.systemPackages = [ pkgs.llm-agents.dsh ];
	my.services.rproxy.routes."clb.${globals.net.tsDomain}".port = port;
	my.services.codex-lb = {
		enable = true;
		host = "0.0.0.0";
		port = port;
		openFirewall = true;
	};
}
