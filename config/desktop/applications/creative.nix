{ pkgs, ... }:

{
	hm.home.packages = with pkgs; [
		darktable

		gimp3
		davinci-resolve

		aseprite
		krita
		godot
		#blender
	];
}
