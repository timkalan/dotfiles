{
  description = "One Flake to rule them all";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    nix-darwin.url = "github:nix-darwin/nix-darwin";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    herdr.url = "github:herdrdev/herdr";
    herdr.inputs.nixpkgs.follows = "nixpkgs";
    herdr.inputs.rust-overlay.follows = "rust-overlay";

    rust-overlay.url = "github:oxalica/rust-overlay";
    rust-overlay.inputs.nixpkgs.follows = "nixpkgs";

    llm-agents.url = "github:numtide/llm-agents.nix";

    zen-browser.url = "github:0xc000022070/zen-browser-flake";
    zen-browser.inputs.nixpkgs.follows = "nixpkgs";
    zen-browser.inputs.home-manager.follows = "home-manager";

    elephant.url = "github:abenz1267/elephant";
    walker.url = "github:abenz1267/walker";
    walker.inputs.elephant.follows = "elephant";
  };

  outputs =
    inputs@{
      self,
      nix-darwin,
      nixpkgs,
      home-manager,
      ...
    }:
    let
      username = "timkalan";
      fullName = "Tim Kalan";
      email = "timkalan99@gmail.com";
      # placeholder — set the real work email locally on the work host
      workEmail = "you@company.example";
      keys = {
        identity = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINgcuYjqqJvCVfJgxCWvjRluyx6OoqdNVXUJdz2n3y5Z";
      };

      darwin = {
        builder = nix-darwin.lib.darwinSystem;
        homeManager = home-manager.darwinModules.home-manager;
      };
      nixos = {
        builder = nixpkgs.lib.nixosSystem;
        homeManager = home-manager.nixosModules.home-manager;
      };

      mkHost =
        platform: hostname:
        {
          isWork ? false,
          homeModules ? [ ],
        }:
        let
          args = {
            inherit
              self
              username
              fullName
              email
              workEmail
              keys
              inputs
              isWork
              ;
          };
        in
        platform.builder {
          specialArgs = args;
          modules = [
            ./hosts/${hostname}

            platform.homeManager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "backup";
                extraSpecialArgs = args;
                users.${username}.imports = [ ./hosts/${hostname}/home.nix ] ++ homeModules;
              };
            }
          ];
        };
    in
    {
      darwinConfigurations = {
        diego = mkHost darwin "diego" { };
        dagda = mkHost darwin "dagda" { isWork = true; };
      };

      nixosConfigurations = {
        davor = mkHost nixos "davor" {
          homeModules = [
            inputs.walker.homeManagerModules.default
            inputs.zen-browser.homeModules.default
          ];
        };
        devon = mkHost nixos "devon" { };
      };

      templates = {
        node = {
          path = ./templates/node;
          description = "Node.js development environment with nodejs_24, corepack, and infisical";
        };
        go = {
          path = ./templates/go;
          description = "Go development environment with gopls, gofumpt, golangci-lint";
        };
        python = {
          path = ./templates/python;
          description = "Python development environment with uv, pyright, and ruff";
        };
        rust = {
          path = ./templates/rust;
          description = "Rust development environment with cargo, rust-analyzer, and clippy";
        };
        default = self.templates.node;
      };
    };
}
