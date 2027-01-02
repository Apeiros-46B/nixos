# Celeron N5095
{ pkgs, ... }:

{
	# need HuC fw for bitrate-controlled hw enc
	hardware.firmware = [ pkgs.linux-firmware ];
	boot.kernelParams = [ "i915.enable_guc=2" ];

	hardware.graphics = {
		enable = true;
		extraPackages = [ pkgs.intel-media-driver ];
	};
}
