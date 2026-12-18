{ lib, pkgs, theme, globals, ... }:

let disableEntrypoints = names: lib.genAttrs names (_: { enabled = false; }); in {
	hm.programs.vicinae = {
		enable = true;
		package = pkgs.vicinae.overrideAttrs (old: {
			patches = (old.patches or []) ++ [ ./vicinae-flat-icons.patch ];
		});

		systemd.enable = true;
		mutableSettings = true;

		settings = {
			tray.enabled = false;
			updates.show_notice = false;

			pop_to_root_on_close = true;
			wrap_navigation = true;
			keybinding = "vim";

			font.normal = {
				family = theme.font.sans;
				size = 10.5;
			};
			theme.dark = {
				name = "system"; # defined below
				icon_theme = "Default";
			};
			launcher_window = {
				client_side_decorations.enabled = false;
				material = "none";
			};

			favorites = [
				"applications:helium"
				"applications:io.github.quodlibet.QuodLibet"
				"applications:thunar"
			];

			providers = {
				ai.enabled = false;
				dictation.enabled = false;
				snippets.enabled = false;

				calculator.preferences.backend = "qalculate";
				files.preferences.excludedIndexingPaths = [
					"${globals.home}/.cache"
					"${globals.home}/.local"
				];

				core.entrypoints = disableEntrypoints [
					"manage-fallback"
					"open-config-file"
					"open-default-config"
					"reload-scripts"
					"report-bug"
					"show-logs"
					"sponsor"
				];
				power.entrypoints = disableEntrypoints [
					"hibernate"
					"soft-reboot"
					"sleep"
				];
				raycast-compat.entrypoints.store.enabled = false;
				browser-extension.entrypoints = disableEntrypoints [
					"clear-history"
					"shortcut-active-tab"
				];
				wm.entrypoints = disableEntrypoints [
					"toggle-floating"
					"toggle-fullscreen"
					"toggle-overview"
				];
				media.entrypoints = disableEntrypoints [
					"toggle-mute"
					"volume-0"
					"volume-100"
					"volume-25"
					"volume-50"
					"volume-75"
					"volume-down"
					"volume-up"
				];
			};
		};

		themes.system = {
			meta = {
				version = 1;
				name = "NixOS System";
				description = "Follows the system theme";
				variant = if theme.dark then "dark" else "light";
			};

			colors = with theme.colorsHash; {
				core = {
					accent = blue;
					accent_foreground = bg0;
					background = bg1;
					foreground = fg0;
					secondary_background = bg2;
					border = bg1;
				};
				main_window = {
					border = bg1;
					outer_border = "#00000000";
				};
				settings_window.border = bg1;
				accents = {
					red = red;
					orange = orange;
					yellow = yellow;
					green = green;
					cyan = aqua;
					blue = blue;
					purple = purple;
					magenta = purple;
				};
				shortcut.border = bg1;
				text = {
					default = fg0;
					muted = fg3;
					danger = red;
					success = green;
					placeholder = fg3;
					selection = {
						foreground = fg0;
						background = bgPurple;
					};
					links = {
						default = aqua;
						visited = purple;
					};
				};
				input = {
					border = bg1;
					border_focus = bg1;
					border_error = bg1;
				};
				button.primary = {
					background = bg2;
					foreground = fg0;
					hover.background = bg3;
					focus.background = "colors.core.accent";
				};
				list.item.hover = {
					foreground = fg2;
					background = bg2;
				};
				list.item.selection = {
					foreground = fg2;
					background = bg2;
					secondary_foreground = fg2;
					secondary_background = bg3;
				};
				grid.item = {
					background = bg2;
					hover.outline = bg1;
					selection.outline = bg1;
				};
				scrollbars.background = bg3;
				loading = {
					bar = fg3;
					spinner = fg3;
				};
			};
		};
	};
}
