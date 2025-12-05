{
  description = "Unreal Tournament 2004 server and client packages with NixOS module";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";

      # Overlay to add our packages to nixpkgs
      overlay = final: prev: {
        ut2004-server = final.callPackage ./pkgs/ut2004-server { };
      };

      pkgs = import nixpkgs {
        inherit system;
        overlays = [ overlay ];
        config.allowUnfree = true;
      };
    in
    {
      packages.${system} = {
        ut2004-server = pkgs.ut2004-server;
        default = pkgs.ut2004-server;
      };

      # NixOS tests
      checks.${system} = {
        # Integration test: full server setup (automated)
        ut2004-server = pkgs.callPackage ./tests/ut2004-server.nix {
          ut2004-server = self;
        };

        # Interactive test: manual testing with port forwarding
        # Run with: nix build .#checks.x86_64-linux.ut2004-server-interactive.driverInteractive
        ut2004-server-interactive = pkgs.callPackage ./tests/ut2004-server-interactive.nix {
          ut2004-server = self;
        };

        # Unit test: config generation logic
        config-generation =
          let
            testResults = import ./tests/config-generation.nix { inherit (pkgs) lib; };
          in
            pkgs.runCommand "ut2004-config-generation-test" {
              inherit testResults;
            } ''
              # Check if any tests failed
              if [ ${toString (builtins.length testResults)} -ne 0 ]; then
                echo "Config generation tests failed:"
                echo '${builtins.toJSON testResults}' | ${pkgs.jq}/bin/jq '.'
                exit 1
              fi

              echo "All ${toString 14} config generation tests passed!" > $out
            '';
      };

      # Development shell with the package available
      devShells.${system}.default = pkgs.mkShell {
        packages = [ pkgs.ut2004-server ];
      };

      # NixOS module (system-independent)
      # This version automatically sets up the overlay so consumers don't have to
      nixosModules.default = { lib, ... }: {
        imports = [ ./modules/ut2004-server.nix ];
        nixpkgs.overlays = lib.mkDefault [ overlay ];
      };
      nixosModules.ut2004-server = self.nixosModules.default;

      # Export overlay for use in other flakes
      overlays.default = overlay;
    };
}
