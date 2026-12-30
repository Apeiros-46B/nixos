# TODO: when to use inputs.*.follows?
{
	inputs = {
		nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
		chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
		sops-nix.url = "github:Mic92/sops-nix";
		home-manager = {
			url = "github:nix-community/home-manager";
			inputs.nixpkgs.follows = "nixpkgs";
		};
		colmena = {
			url = "github:nix-community/colmena/v0.6.0";
			inputs.nixpkgs.follows = "nixpkgs";
		};
		nix-index-database = {
			url = "github:nix-community/nix-index-database";
			inputs.nixpkgs.follows = "nixpkgs";
		};

		helium.url = "github:oxcl/nix-flake-helium-browser";
		treesitter.url = "github:tree-sitter/tree-sitter";
		nvim.url = "github:nix-community/neovim-nightly-overlay";
		f2k.url = "github:fortuneteller2k/nixpkgs-f2k";

		niri = {
			url = "github:bugeats/niri-flake";
			# first rev with on-xdg-activate window rule
			inputs.niri-unstable = {
				url = "github:niri-wm/niri/e9b215fef4b11ad36776553fb8bd45118ef03b03";
				flake = false;
			};
		};
		quickshell = {
			url = "git+https://git.outfoxxed.me/outfoxxed/quickshell";
			inputs.nixpkgs.follows = "nixpkgs";
		};
		qml-niri = {
			url = "github:imiric/qml-niri/main";
			inputs.nixpkgs.follows = "nixpkgs";
			inputs.quickshell.follows = "quickshell";
		};

		st.url = "github:Apeiros-46B/st";

		nixarr.url = "github:nix-media-server/nixarr";
		copyparty.url = "github:9001/copyparty";
		shimmie2.url = "github:Apeiros-46B/shimmie2";
		sidechain.url = "github:Apeiros-46B/sidechain";
		tspmo.url = "github:Apeiros-46B/tspmo";

		llm-agents.url = "github:numtide/llm-agents.nix";
		codex-lb.url = "github:Soju06/codex-lb";
	};

	outputs = inputs: (import ./hosts inputs);
}
