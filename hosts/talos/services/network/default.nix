{ ... }:

{
	imports = [
		./acme.nix
		./tailscale.nix
	];

	my.services.rproxy = {
		enable = true;
		upstreamHosts = [ "hephaestus" "mnemosyne" ];
	};

	# TODO: move into rproxy module itself
	services.nginx.appendHttpConfig = "proxy_headers_hash_bucket_size 128;";

	services.nginx.virtualHosts."_" = {
		default = true;
		rejectSSL = true;
		locations."/".return = "404";
	};
}
