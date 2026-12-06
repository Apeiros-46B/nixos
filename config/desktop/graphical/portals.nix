{ pkgs, ... }:

{
	xdg.portal = {
		enable = true;
		extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
		config = {
			niri = {
				default = [ "gtk" ];
				"org.freedesktop.impl.portal.ScreenCast" = [ "gnome" ];
			};
			awesome.default = [ "gtk" ];
			common.default = [ "gtk" ];
		};
	};
}
