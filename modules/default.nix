# IMPORTANT: never use pkgs.lib for modules that package my derivations. instead, use the
# lib input. pkgs.lib results in infinite recursion and the error doesn't tell you where it is
{ ... }:

{
	imports = [
		./codex-lb.nix
		./dufs.nix
		./playit.nix
		./rproxy.nix
		./shimmie.nix
		./syncthing.nix
		./tbots.nix
		./widevine.nix
	];
}
