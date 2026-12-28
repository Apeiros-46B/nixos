# TODO: when to use inputs.*.follows?
{
	inputs = {
		nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
		chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
		home-manager = {
			url = "github:nix-community/home-manager";
			inputs.nixpkgs.follows = "nixpkgs";
		};
		nix-index-database = {
			url = "github:nix-community/nix-index-database";
			inputs.nixpkgs.follows = "nixpkgs";
		};

		sops-nix.url = "github:Mic92/sops-nix";
		nixarr.url = "github:nix-media-server/nixarr";

		treesitter.url = "github:tree-sitter/tree-sitter";
		helium.url = "github:oxcl/nix-flake-helium-browser";
		nvim.url = "github:nix-community/neovim-nightly-overlay";
		niri = {
			url = "github:bugeats/niri-flake";
			# first rev with on-xdg-activate window rule
			inputs.niri-unstable = {
				url = "github:niri-wm/niri/e9b215fef4b11ad36776553fb8bd45118ef03b03";
				flake = false;
			};
		};
		f2k.url = "github:fortuneteller2k/nixpkgs-f2k";
		st.url = "github:Apeiros-46B/st";

		quickshell = {
			url = "git+https://git.outfoxxed.me/outfoxxed/quickshell";
			inputs.nixpkgs.follows = "nixpkgs";
		};
		qml-niri = {
			url = "github:imiric/qml-niri/main";
			inputs.nixpkgs.follows = "nixpkgs";
			inputs.quickshell.follows = "quickshell";
		};

		copyparty.url = "github:9001/copyparty";
		septabee.url = "github:Ap6661/septabee-flake";

		shimmie2.url = "github:Apeiros-46B/shimmie2";
		sidechain.url = "github:Apeiros-46B/sidechain";
		tspmo.url = "github:Apeiros-46B/tspmo";

		llm-agents.url = "github:numtide/llm-agents.nix";
		codex-lb.url = "github:Soju06/codex-lb";
	};

	outputs = inputs: (import ./hosts inputs);
}
