{
  config,
  pkgs,
  lib,
  ...
}:

{
  # 1. Add qtdeclarative to your user packages to provide the 'qmlls' binary
  home.packages = with pkgs; [
    qt6.qtdeclarative
  ];

  
  programs.vscodium = {
    enable = true;
    package = pkgs.vscodium;

    profiles.default = {
      extensions = with pkgs.vscode-marketplace; [
        jnoortheen.nix-ide
        johnnymorganz.stylua
        asvetliakov.vscode-neovim
        mvllow.rose-pine
        ravenothere.rose-pine-symbols
        theqtcompany.qt-qml # This handles QML language features
        delgan.qml-format
        # 4.0.1: the overlay's remove-chmod.patch no longer applies (upstream now chmods only when the
        # mode is wrong, and store files are already r-x), and 4.x starts server/bin/luals first, its own
        # prebuilt binary: point that at nixpkgs' server too, as the overlay does for lua-language-server.
        # shortcut: drop this override once nix-vscode-extensions updates its sumneko.lua fix.
        (sumneko.lua.overrideAttrs (old: {
          patches = [ ];
          postInstall = (old.postInstall or "") + ''
            ln -sf ${pkgs.lua-language-server}/bin/lua-language-server $out/$installPrefix/server/bin/luals
          '';
        }))
        naumovs.color-highlight
        anthropic.claude-code
      ];

      keybindings = [
        {
          key = "ctrl+shift+alt+r";
          command = "workbench.action.reloadWindow";
        }
        {
          key = "ctrl+pageup";
          command = "workbench.action.previousEditor";
        }
        {
          key = "ctrl+pagedown";
          command = "workbench.action.nextEditor";
        }
        {
          key = "ctrl+shift+up";
          command = "editor.action.moveLinesUpAction";
          when = "editorTextFocus && !editorReadonly";
        }
        {
          key = "ctrl+shift+down";
          command = "editor.action.moveLinesDownAction";
          when = "editorTextFocus && !editorReadonly";
        }
        {
          key = "shift+alt+up";
          command = "editor.action.insertCursorAbove";
          when = "editorTextFocus";
        }
        {
          key = "shift+alt+down";
          command = "editor.action.insertCursorBelow";
          when = "editorTextFocus";
        }
        {
          key = "shift+m";
          command = "workbench.action.previousEditor";
          when = "editorTextFocus && vim.active && vim.mode == 'Normal'";
        }
        {
          key = "shift+i";
          command = "workbench.action.nextEditor";
          when = "editorTextFocus && vim.active && vim.mode == 'Normal'";
        }
      ];

      userSettings = {
        # Home Manager installs the extensions: VSCodium's own updates left an older Claude Code
        # registered over Home Manager's newer one.
        "extensions.autoUpdate" = false;
        "extensions.autoCheckUpdates" = false;
        # Matugen's live Material You palette, layered on top of the Rosé Pine base theme below.
        # We don't use the "Matugen" theme extension itself (haikalllp.matugen-theme, removed
        # above): it works by having an external tool overwrite a JSON file inside its own
        # install directory, but home-manager installs extensions read-only from the Nix store,
        # so that file can never actually be updated. colorCustomizations.import has no such
        # problem — it just reads a plain file from an ordinary writable path, which
        # color-schemes/set-theme.sh keeps symlinked to the active matugen scheme.
        "workbench.colorCustomizations" = {
          "import" = "${config.xdg.configHome}/vscodium/colors.json";
        };
        "workbench.statusBar.visible" = false;
        "window.menuBarVisibility" = "hidden";
        "window.commandCenter" = false;
        "workbench.layoutControl.enabled" = false;
        "workbench.browser.showInTitleBar" = false;
        "workbench.editor.enablePreview" = false;
        "editor.minimap.enabled" = false;
        "window.customTitleBarVisibility" = "windowed";
        "window.titleBarStyle" = "native";
        "keyboard.dispatch" = "keyCode";
        "files.exclude" = {
          "**/.git" = true;
          "**/.svn" = true;
          "**/.hg" = true;
          "**/.DS_Store" = true;
          "**/Thumbs.db" = true;
          "**/.vscode" = true;
          "**/stubs" = true;
          "**/.luarc.json" = true;
          "**/flake.lock" = true;
          "**/LICENSE" = true;
        };

        "qml.qmlls.args" = [ "-E" ];
        "qml.qmlls.useQmlImportPathEnvVar" = true;

        # Use Rubik as the primary font
        "editor.fontFamily" = "'Rubik', 'monospace', monospace";

        "editor.fontSize" = 16;

        "workbench.colorTheme" = "Matugen Bordered";
        
        "workbench.editor.editorActionsLocation" = "hidden";

        # Qt extension: silence popups and the welcome page
        "qt-core.showWelcomePageOnActivation" = false;
        "qt-core.doNotAskForDefaultQtInstallationRoot" = true;
        "qt-core.doNotAskForVCPKG" = true;
        "qt-qml.doNotAskForQmllsDownload" = true;

        # Fix "Cannot start QML language server. not found"
        "qt-qml.qmlls.customExePath" = "${pkgs.qt6.qtdeclarative}/bin/qmlls";

        "workbench.editorAssociations" = {
          "{git,gitlens,chat-editing-snapshot-text-model,copilot,git-graph,git-graph-3}:/**/*.qrc" = "default";
          "*.qrc" = "qt-core.qrcEditor";
        };

        # Disabled since standard Rubik does not feature programming ligatures
        "editor.fontLigatures" = false;

        # Set line numbers to relative
        "editor.lineNumbers" = "relative";

        # 2. Force VSCodium to associate .qml files with the QML language
        "files.associations" = {
          "*.qml" = "qml";
        };
        "extensions.experimental.affinity" = {
          "asvetliakov.vscode-neovim" = 1;
        };
        "[lua]" = {
          "editor.defaultFormatter" = "JohnnyMorganz.stylua";
        };
      };
    };
  };
}
