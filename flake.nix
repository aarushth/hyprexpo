{
  description = "hyprexpo — multi-monitor workspace overview plugin for Hyprland";

  inputs = {
    # Tracks Hyprland main (the plugin uses post-0.57.0 headers). Users override it with
    #   inputs.hyprexpo.inputs.hyprland.follows = "hyprland";
    hyprland.url = "github:hyprwm/Hyprland";
    nixpkgs.follows = "hyprland/nixpkgs";
    systems.follows = "hyprland/systems";
  };

  outputs =
    {
      self,
      nixpkgs,
      hyprland,
      systems,
      ...
    }:
    let
      eachSystem = nixpkgs.lib.genAttrs (import systems);
      pkgsFor = eachSystem (
        system:
        import nixpkgs {
          inherit system;
          overlays = [ hyprland.overlays.hyprland-packages ];
        }
      );

      mkHyprexpo =
        pkgs: hyprlandPkg:
        hyprlandPkg.stdenv.mkDerivation {
          pname = "hyprexpo";
          version = nixpkgs.lib.removePrefix "v" (nixpkgs.lib.trim (builtins.readFile ./VERSION));
          src = ./.;

          # scripts/version.sh is run by meson at configure time.
          postPatch = "patchShebangs scripts";

          nativeBuildInputs = with pkgs; [
            meson
            ninja
            pkg-config
          ];
          buildInputs = [
            hyprlandPkg
            pkgs.lua5_4
          ] ++ hyprlandPkg.buildInputs;

          doCheck = true;

          meta = {
            description = "Multi-monitor workspace overview for Hyprland";
            homepage = "https://github.com/aarushth/hyprexpo";
            license = nixpkgs.lib.licenses.bsd3;
            platforms = hyprlandPkg.meta.platforms;
          };
        };
    in
    {
      packages = eachSystem (system: rec {
        hyprexpo = mkHyprexpo pkgsFor.${system} pkgsFor.${system}.hyprland;
        default = hyprexpo;
      });

      # Builds against whatever `hyprland` is in the consumer's pkgs.
      overlays.default = final: prev: {
        hyprlandPlugins = (prev.hyprlandPlugins or { }) // {
          hyprexpo = mkHyprexpo final final.hyprland;
        };
      };

      devShells = eachSystem (system: {
        default = pkgsFor.${system}.mkShell {
          inputsFrom = [ self.packages.${system}.hyprexpo ];
          # Hyprland itself, so scripts/run-nested.sh runs the build the plugin compiles against.
          # (`hyprland` alone would name the flake input, not the package.)
          packages = with pkgsFor.${system}; [
            pkgsFor.${system}.hyprland
            clang-tools
            gnumake
            cmake
            inotify-tools
          ];
        };
      });

      formatter = eachSystem (system: pkgsFor.${system}.nixfmt-rfc-style);
    };
}
