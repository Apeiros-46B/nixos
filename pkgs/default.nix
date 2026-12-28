inputs:

[
	inputs.helium.overlays.default
	inputs.nvim.overlays.default
	inputs.niri.overlays.niri
	inputs.f2k.overlays.compositors
	inputs.f2k.overlays.window-managers
	inputs.copyparty.overlays.default
	inputs.llm-agents.overlays.shared-nixpkgs

	(import ./derivations)
	(import ./overrides)
]
