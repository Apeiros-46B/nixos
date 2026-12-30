{ pkgs, globals, ... }:

{
	users.users.${globals.user}.extraGroups = [ "video" "render" ];

	boot.initrd.kernelModules = [ "amdgpu" ];
	services.xserver.videoDrivers = [ "amdgpu" ];

	hardware = {
		graphics = {
			enable = true;
			enable32Bit = true;
			extraPackages = with pkgs; [
				rocmPackages.clr.icd
			];
		};
		amdgpu.opencl.enable = true;
	};

	nixpkgs.config.rocmSupport = true;

	environment.systemPackages = with pkgs; [
		rocmPackages.rocminfo
		rocmPackages.clr.icd
		clinfo
	];
	systemd.tmpfiles.rules = [
		"L+    /opt/rocm   -    -    -     -    ${pkgs.rocmPackages.clr}"
	];

	hm.programs.niri.settings.outputs.DP-1 = {
		position = {
			x = 0;
			y = 0;
		};
		mode = {
			width = 2560;
			height = 1440;
			refresh = 180.002;
		};
		scale = 4.0 / 3.0;
	};
}
