{
  description = "Personal blog built with Typst HTML export and Tufte CSS";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      # The built site. `nix build` produces ./result with the HTML.
      packages = forAllSystems (pkgs: {
        default = pkgs.stdenvNoCC.mkDerivation {
          name = "site";
          src = self;
          nativeBuildInputs = [ pkgs.typst ];
          buildPhase = "bash ./build.sh";
          installPhase = "cp -r out $out";
        };
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = [ pkgs.typst pkgs.python3 ];
        };
      });

      # `nix run .#build` and `nix run .#serve`, from the repo root.
      apps = forAllSystems (pkgs:
        let
          build = pkgs.writeShellApplication {
            name = "build-site";
            runtimeInputs = [ pkgs.typst ];
            text = ''exec bash "$PWD/build.sh"'';
          };
          serve = pkgs.writeShellApplication {
            name = "serve-site";
            runtimeInputs = [ pkgs.python3 ];
            text = ''exec python3 -m http.server "''${1:-8000}" -d "$PWD/out"'';
          };
        in
        {
          build = {
            type = "app";
            program = "${build}/bin/build-site";
            meta.description = "Compile content/ into out/";
          };
          serve = {
            type = "app";
            program = "${serve}/bin/serve-site";
            meta.description = "Serve out/ on localhost";
          };
        });
    };
}
