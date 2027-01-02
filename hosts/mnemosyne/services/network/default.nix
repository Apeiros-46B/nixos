{ hosts, ... }:

{
	my.services.rproxy.backendAddress = hosts.mnemosyne.ip.lan;
}
