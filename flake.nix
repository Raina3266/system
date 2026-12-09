{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    # Hold only WeChat at the installed build until nixpkgs#599986 is fixed.
    nixpkgs-wechat = {
      url = "github:nixos/nixpkgs/2786a2a72088ecf32aea5b3ec52099e6a7cff78f";
      flake = false;
    };
    nixGL.url = "github:nix-community/nixGL";

    astal = {
      url = "github:Aylur/astal";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    ags = {
      url = "github:Aylur/ags";
      inputs.astal.follows = "astal";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Track upstream sources through flake.lock instead of fixed release tags.
    niri-window-buttons = {
      url = "github:adelmonte/niri_window_buttons";
      flake = false;
    };
    waybar-ycal = {
      url = "github:yagybaba/waybar-ycal";
      flake = false;
    };
    dolphin-gdrive-actions = {
      url = "github:sktk4/dolphin-gdrive-actions/main";
      flake = false;
    };

    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    
    delta.url = "github:zed-industries/delta-nix";
    
    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Builds the scripts/ workspace's dependencies once into a shared artifact
    # the per-crate derivations reuse. It declares no inputs of its own, so
    # there is no nixpkgs to follow; `crane.mkLib pkgs` binds it to ours.
    crane.url = "github:ipetkov/crane";
  };

  outputs =
    {
      nixpkgs,
      ...
    }@inputs:
    let
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
    in
    {
      nixosConfigurations.raina = nixpkgs.lib.nixosSystem {
        modules = [
          {
            nixpkgs.hostPlatform = "x86_64-linux";
          }
          ./nixos
        ];
        specialArgs = {
          inherit inputs;
        };
      };

      # Devshell for scripts/. Nix gives each derivation its own pkg-config and
      # libraries, but a plain shell — and the editor's rust-analyzer — sees
      # only the user profile, so D-Bus bindings fail their build scripts.
      # Enter it with `nix develop .#rust`, or a local untracked .envrc.
      devShells.x86_64-linux.rust = pkgs.mkShell {
        nativeBuildInputs = [ pkgs.pkg-config ];
        buildInputs = [ pkgs.dbus ];
      };
    };
}
