{
  description = "Markdown to HTML static site generator";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.05";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        site = pkgs.callPackage ./package.nix { };
      in
      {
        packages.default = site;

        devShells.default = pkgs.mkShell {
          packages = with pkgs; [
            curl
            ninja
            pandoc
            wrangler
            zsh
          ];
          shellHook = ''
            out="''${out:-$PWD/outputs/out}"
            mkdir -p "$out"
            ${site.mkBuildNinja {
              inherit (site) buildNinja;
              src = "$PWD";
              out = "$out";
              builddir = "$PWD/outputs";
            }}
            export PROMPTPREFIX=grimstride
          '';
        };
      }
    );
}
