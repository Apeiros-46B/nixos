{ inputs, pkgs, config, theme, ... }:

{
	imports = [
		inputs.niri.nixosModules.niri
	];

	programs.niri = {
		enable = true;
		package = pkgs.niri-unstable;
	};

	hm = { options, ... }: {
		systemd.user.targets.niri-session = {
			Unit = {
				Description = "Niri Compositor Session";
				Documentation = [ "man:systemd.special(7)" ];
				BindsTo = [ "graphical-session.target" ];
				Wants = [ "graphical-session-pre.target" ];
				After = [ "graphical-session-pre.target" ];
			};
		};

		programs.niri.settings = {
			input = {
				keyboard = {
					repeat-delay = 350;
					repeat-rate = 75;
				};
				touchpad = {
					tap = true;
					accel-speed = 0.8;
					accel-profile = "flat";
					tap-button-map = "left-right-middle";
					click-method = "clickfinger";
				};
				mouse = {
					accel-speed = 0.0;
					accel-profile = "flat";
				};
				trackpoint = {
					accel-speed = 0.2;
					accel-profile = "flat";
					scroll-method = "on-button-down";
					scroll-button = 274;
				};
				focus-follows-mouse.max-scroll-amount = "0%";
			};
			switch-events.lid-close.action.spawn = "swaylock";
			binds = with config.hm.lib.niri.actions; let
				sh = spawn "sh" "-c";
				vici = spawn "vicinae";
				playerctl = spawn "playerctl" "-p" "quodlibet,%any";
				no-repeat = action: { repeat = false; inherit action; };
				allow-when-locked = action: { allow-when-locked = true; inherit action; };
			in {
				"Mod+Escape".action = toggle-keyboard-shortcuts-inhibit;
				"Mod+Tab".action = toggle-overview;
				"Mod+Shift+Q".action = spawn "swaylock";
				"Ctrl+Alt+Delete".action = quit;
				"Ctrl+Shift+Delete".action = power-off-monitors;

				"Ctrl+Shift+Escape" = no-repeat (spawn "foot" "-e" "btop");
				"Mod+Return"        = no-repeat (spawn "foot");

				"Mod+Space"   = no-repeat (vici "open");
				"Mod+Shift+T" = no-repeat (vici "vicinae://launch/core/search-tray");
				"Mod+Shift+E" = no-repeat (vici "vicinae://launch/core/search-emojis");
				"Mod+Shift+W" = no-repeat (vici "vicinae://launch/wm/switch-windows");
				"Mod+Shift+V" = no-repeat (vici "vicinae://launch/browser-extension/browse-tabs");
				"Mod+Shift+B" = no-repeat (vici "vicinae://launch/browser-extension/browse-bookmarks");
				"Mod+Shift+N" = no-repeat (vici "vicinae://launch/browser-extension/browse-history");
				"Mod+Shift+D" = no-repeat (vici "vicinae://launch/files/search");
				"Mod+V"       = no-repeat (vici "vicinae://launch/clipboard/history");

				"Mod+E" = no-repeat (spawn "emacsclient" "-a" "" "-c");
				"Mod+Shift+S" = no-repeat (sh "niri msg action screenshot"); # probably native way to to this without client subproc
				"Mod+Ctrl+Shift+S" = no-repeat (sh ''
					file="$(${pkgs.coreutils}/bin/mktemp)"
					grim -g "$(slurp)" "$file" && imv "$file"; rm "$file"
				'');
				"Mod+0" = allow-when-locked (
					sh ''notify-send "$(date '+%Y/%m/%d:%u -> %H:%M:%S')" "$(acpi | grep 'Battery 0')"''
				);

				"XF86AudioRaiseVolume" = allow-when-locked (
					spawn "wpctl" "set-volume" "@DEFAULT_AUDIO_SINK@" "5%+"
				);
				"XF86AudioLowerVolume" = allow-when-locked (
					spawn "wpctl" "set-volume" "@DEFAULT_AUDIO_SINK@" "5%-"
				);
				"XF86AudioMute" = allow-when-locked (
					spawn "wpctl" "set-mute" "@DEFAULT_AUDIO_SINK@" "toggle"
				);
				"XF86AudioMicMute" = allow-when-locked (
					spawn "wpctl" "set-mute" "@DEFAULT_AUDIO_SOURCE@" "toggle"
				);

				"XF86AudioRewind"  = allow-when-locked (playerctl "position" "15-");
				"XF86AudioForward" = allow-when-locked (playerctl "position" "15+");
				"XF86AudioPrev"    = allow-when-locked (playerctl "previous");
				"XF86AudioNext"    = allow-when-locked (playerctl "next");
				"XF86AudioPlay"    = allow-when-locked (playerctl "play-pause");

				"XF86MonBrightnessUp" = allow-when-locked (spawn "brightnessctl" "set" "5%+");
				"XF86MonBrightnessDown" = allow-when-locked (spawn "brightnessctl" "set" "5%-");

				"Mod+C" = no-repeat (close-window);
				"Mod+F".action = fullscreen-window;
				"Mod+Ctrl+F".action = toggle-windowed-fullscreen;
				"Mod+Shift+F".action = toggle-window-floating;
				"Alt+Tab".action = switch-focus-between-floating-and-tiling;

				"Mod+H".action = focus-column-left;
				"Mod+J".action = focus-window-or-workspace-down;
				"Mod+K".action = focus-window-or-workspace-up;
				"Mod+L".action = focus-column-right;
				"Mod+Shift+H".action = move-column-left;
				"Mod+Shift+J".action = move-window-down-or-to-workspace-down;
				"Mod+Shift+K".action = move-window-up-or-to-workspace-up;
				"Mod+Shift+L".action = move-column-right;
				"Mod+G".action = focus-column-first;
				"Mod+Shift+G".action = focus-column-last;
				"Mod+Ctrl+G".action = move-column-to-first;
				"Mod+Ctrl+Shift+G".action = move-column-to-last;
				"Mod+Shift+C".action = center-column;
				"Mod+M".action = maximize-column;
				"Mod+Y".action = set-column-width "-10%";
				"Mod+O".action = set-column-width "+10%";
				"Mod+P".action = consume-window-into-column;
				"Mod+Shift+P".action = expel-window-from-column;
				"Mod+Shift+Y".action = consume-or-expel-window-left;
				"Mod+Shift+O".action = consume-or-expel-window-right;
				"Mod+R".action = switch-preset-column-width;
				"Mod+Q".action = switch-preset-window-height;
				"Mod+T".action = toggle-column-tabbed-display;

				"Mod+1".action = focus-workspace 1;
				"Mod+2".action = focus-workspace 2;
				"Mod+3".action = focus-workspace 3;
				"Mod+4".action = focus-workspace 4;
				"Mod+5".action = focus-workspace 5;
				"Mod+6".action = focus-workspace 6;
				"Mod+7".action = focus-workspace 7;
				"Mod+8".action = focus-workspace 8;
				"Mod+Shift+1".action = move-column-to-index 1;
				"Mod+Shift+2".action = move-column-to-index 2;
				"Mod+Shift+3".action = move-column-to-index 3;
				"Mod+Shift+4".action = move-column-to-index 4;
				"Mod+Shift+5".action = move-column-to-index 5;
				"Mod+Shift+6".action = move-column-to-index 6;
				"Mod+Shift+7".action = move-column-to-index 7;
				"Mod+Shift+8".action = move-column-to-index 8;
				"Mod+U".action = focus-workspace-down;
				"Mod+I".action = focus-workspace-up;
				"Mod+Shift+U".action = move-column-to-workspace-down;
				"Mod+Shift+I".action = move-column-to-workspace-up;
				"Mod+Ctrl+U".action = move-workspace-down;
				"Mod+Ctrl+I".action = move-workspace-up;

				"Mod+Ctrl+H".action = focus-monitor-left;
				"Mod+Ctrl+J".action = focus-monitor-down;
				"Mod+Ctrl+K".action = focus-monitor-up;
				"Mod+Ctrl+L".action = focus-monitor-right;
				"Mod+Ctrl+Shift+H".action = move-column-to-monitor-left;
				"Mod+Ctrl+Shift+J".action = move-column-to-monitor-down;
				"Mod+Ctrl+Shift+K".action = move-column-to-monitor-up;
				"Mod+Ctrl+Shift+L".action = move-column-to-monitor-right;
			};
			window-rules = [
				{
					matches = [
						{ app-id = "^Xephyr$"; }
						{ app-id = "Xwayland$"; }
						{ app-id = "^gamescope$"; }
					];
					open-fullscreen = true;
				}
				{
					matches = [
						{ app-id = "^helium$"; }
						{ app-id = "^gimp-3.0$"; }
						{ app-id = "^org.darktable.darktable$"; title = "darktable"; }
					];
					open-maximized = true;
				}
				{
					matches = [
						{ app-id = "^imv$"; }
						{ app-id = "^blueman-manager$"; }
						{ app-id = "^nm-connection-editor$"; }
						{ app-id = "^Thunar$"; title = "^File Operation Progress$"; }
						{ app-id = "^Thunar$"; title = "^Rename \".*\"$"; }
						{ app-id = "^firefox$"; title = "^Picture-in-Picture$"; }
					];
					open-floating = true;
				}
				{
					matches = [ { app-id = "steam"; title = "^notificationtoasts_\\d+_desktop$"; } ];
					default-floating-position = {
						x = 10;
						y = 10;
						relative-to = "bottom-right";
					};
				}
			];
			layer-rules = [
				{
					matches = [
						{ namespace = "^vicinae$"; }
						{ namespace = "^quickshell$"; }
					];
					shadow.enable = true;
				}
				{
					matches = [{ namespace = "^awww-daemon$"; }];
					place-within-backdrop = true;
				}
			];
			layout = {
				gaps = 8;
				focus-ring.enable = false;
				border.enable = false;
				background-color = "transparent";
				shadow = {
					enable = true;
					color = "#00000020";
					offset.y = 0;
					softness = 32;
					spread = 4;
				};
				insert-hint = {
					enable = true;
					display.color = "${theme.colorsHash.blue}33";
				};
				tab-indicator = {
					enable = true;
					place-within-column = true;
					position = "left";
					length.total-proportion = 1.;
					width = 8;
					gap = 0;
					gaps-between-tabs = 2;
					active.color = "${theme.colorsHash.blue}";
					inactive.color = "${theme.colorsHash.bg3}";
				};
				default-column-width.proportion = 1. / 2.;
				preset-column-widths = [
					{ proportion = 1. / 3.; }
					{ proportion = 1. / 2.; }
					{ proportion = 2. / 3.; }
				];
				preset-window-heights = [
					{ proportion = 1. / 3.; }
					{ proportion = 1. / 2.; }
					{ proportion = 1.; }
				];
			};
			overview.workspace-shadow.enable = false;
			cursor = {
				theme = config.hm.home.pointerCursor.name;
				size = config.hm.home.pointerCursor.size;
				hide-when-typing = false;
			};
			hotkey-overlay.skip-at-startup = true;
			gestures.hot-corners.enable = false;
			animations.slowdown = 0.75;
			prefer-no-csd = true;
			screenshot-path = "~/pic/scr/niri_%Y%m%d_%H%M%S.png";
			xwayland-satellite = {
				enable = true;
				path = "${pkgs.xwayland-satellite}/bin/xwayland-satellite";
			};
			spawn-at-startup = [
				# bootstrap systemd stuff
				{
					command = [
						"sh"
						"-c"
						"${pkgs.dbus}/bin/dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP DISPLAY && \
						${pkgs.systemd}/bin/systemctl --user reset-failed \
						${pkgs.systemd}/bin/systemctl --user restart awww quickshell"
					]; # HACK: ^^^ restart the services surgically. in the future, we need to somehow re-trigger graphical-session with WAYLAND_DISPLAY without killing niri, so that awww, qs, etc restart automatically
				}
			];
		};

		# background blur and on-xdg-activate
		# not exposed as native options by niri-flake yet
		programs.niri.config = let
			inherit (inputs.niri.lib.kdl) plain leaf;
		in options.programs.niri.config.default ++ [
			(plain "blur" [
				(leaf "passes" 3)
				(leaf "offset" 8.0)
				(leaf "noise" (if theme.dark then 0.15 else 0.5))
			])
			(plain "window-rule" [
				(leaf "match" { is-active = false; })
				(leaf "exclude" { app-id = "^helium$"; })
				(leaf "exclude" { app-id = "^org.darktable.darktable$"; })
				(leaf "opacity" 0.8)
				(plain "background-effect" [
					(leaf "blur" true)
					(leaf "xray" true)
				])
			])
			(plain "window-rule" [
				(leaf "match" { app-id = "^helium$"; })
				(leaf "on-xdg-activate" "ignore")
			])
		];
	};
}
