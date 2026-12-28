{ pkgs, ... }:

{
	environment.systemPackages = with pkgs.llm-agents; [ codex ];
}
