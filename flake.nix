{
  description = "git-native-issuez releases: distributed issue tracking embedded in Git";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { self, nixpkgs }:
    let
      # The release: its version, and per flavor and system the archive's
      # URL and SHA-256. scripts/update.sh writes it from SHA256SUMS.
      sources = builtins.fromJSON (builtins.readFile ./sources.json);
      # nixpkgs' systems: it no longer has x86_64-darwin (Intel Macs).
      systems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
      build = pkgs: flavor: pkgs.callPackage ./package.nix { inherit sources flavor; };
      packagesOf = pkgs: self.packages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      packages = forAll (pkgs: rec {
        full = build pkgs "full";
        minimal = build pkgs "minimal";
        git-native-issuez = full;
        default = full;
      });

      apps = forAll (
        pkgs:
        let
          app = p: {
            type = "app";
            program = "${p}/bin/git-issue";
            meta.description = p.meta.description;
          };
        in
        {
          default = app (packagesOf pkgs).full;
          minimal = app (packagesOf pkgs).minimal;
        }
      );

      overlays.default = final: prev: {
        git-native-issuez = build final "full";
        git-native-issuez-minimal = build final "minimal";
      };

      # Each flavor reports the release's version and keeps an issue in a
      # repository, also as `git issue`.
      checks = forAll (
        pkgs:
        nixpkgs.lib.mapAttrs
          (
            flavor: pkg:
            pkgs.runCommand "git-native-issuez-${flavor}-test"
              {
                nativeBuildInputs = [
                  pkg
                  pkgs.git
                ];
              }
              ''
                export HOME=$TMPDIR
                git-issue version | grep -Fx "git-issue version ${pkg.version}"
                git init -q repo && cd repo
                git config user.name Nix
                git config user.email nix@example.org
                git-issue create "Test issue"
                git issue ls | grep -F "Test issue"
                touch $out
              ''
          )
          {
            inherit ((packagesOf pkgs)) full minimal;
          }
      );

      formatter = forAll (pkgs: pkgs.nixfmt);
    };
}
