# Save as: ./flake.nix
{
  description = "My Original NixOS Configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    hexecute.url = "github:ThatOtherAndrew/Hexecute";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-vscode-extensions = {
      url = "github:nix-community/nix-vscode-extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    matugen.url = "github:InioX/matugen";

    pixie-sddm.url = "github:xCaptaiN09/pixie-sddm";

    maccel.url = "github:Gnarus-G/maccel";

    loaf.url = "github:m-uvex/loaf-fm";
  
    omniformis.url = "path:/home/boing/Dotfiles";
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-26.11";
  };

  outputs = inputs: {
    nixosConfigurations."nixos" = inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";

      # Passes inputs to system-level configuration.nix
      specialArgs = { inherit inputs; };

      modules = [
        ./hosts/nixos/default.nix
        inputs.maccel.nixosModules.default
        # the keyboard layout of the login screen and the consoles: the Dotfiles' one
        # KeyboardLayout setting (hypr/modules/variables.lua), the same as Hyprland's
        inputs.omniformis.nixosModules.keyboard
        # Free Hand, the screen AI (~/Dotfiles/docs/screen-ai.md)
        inputs.omniformis.nixosModules.freehand
        { services.freehand = { enable = true; user = "boing"; }; }
        # Magnitude: the local AI for models bigger than the graphics card (~/Dotfiles/docs/assistant.md)
        inputs.omniformis.nixosModules.magnitude
        {
          services.dotfiles-magnitude = {
            enable = true;
            modelsDir = "/run/media/boing/Games/magnitude-models";
          };
          # the Games drive (USB SSD), mounted at boot where the file manager put it; fine without it
          fileSystems."/run/media/boing/Games" = {
            device = "/dev/disk/by-uuid/4abb8506-c5f7-4f9f-a605-5aa0cab4e85a";
            fsType = "ext4";
            options = [ "nofail" "nosuid" "nodev" "x-systemd.device-timeout=10s" ];
          };
        }
        inputs.home-manager.nixosModules.home-manager
        {
          nixpkgs.overlays = [
            inputs.nix-vscode-extensions.overlays.default
          ];

          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          # Passes inputs into home.nix and submodules like matugen.nix
          home-manager.extraSpecialArgs = { inherit inputs; };
          home-manager.backupFileExtension = "backup";

          home-manager.users.boing = {
            imports = [
              ./modules/home/default.nix
            ];
          };
        }
      ];
    };
  };
}
