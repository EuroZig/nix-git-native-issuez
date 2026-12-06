# nix-git-native-issuez

A Nix flake for [git-native-issuez](https://github.com/EuroZig/git-native-issuez):
distributed issue tracking embedded in Git. It installs the release
archives, the same signed and tested builds the other installers use, and
follows every release: the release workflow points `sources.json` at it,
checks it and tags this repository `vX.Y.Z`.

## Usage

```sh
nix run github:EuroZig/nix-git-native-issuez -- version
nix profile install github:EuroZig/nix-git-native-issuez           # full
nix profile install github:EuroZig/nix-git-native-issuez#minimal   # no TUI, no MCP server
```

`git-issue` is on `PATH` with its `git-issue-<command>` entry points, so
`git issue` works too, with the man pages and the bash, zsh and fish
completions.

A release, pinned in a flake:

```nix
{
  inputs.git-native-issuez.url = "github:EuroZig/nix-git-native-issuez/v0.7.1";

  outputs = { nixpkgs, git-native-issuez, ... }: {
    # git-native-issuez.packages.${system}.default (or .minimal), or the
    # overlay: pkgs.git-native-issuez and pkgs.git-native-issuez-minimal.
    nixosConfigurations.host = nixpkgs.lib.nixosSystem {
      modules = [
        { nixpkgs.overlays = [ git-native-issuez.overlays.default ]; }
        ({ pkgs, ... }: { environment.systemPackages = [ pkgs.git-native-issuez ]; })
      ];
    };
  };
}
```

## Systems

| System | |
| --- | --- |
| `x86_64-linux`, `aarch64-linux` | static (musl) builds, NixOS included |
| `aarch64-darwin` | Apple silicon |

Intel Macs aren't in nixpkgs any more: use the
[Homebrew tap](https://github.com/EuroZig/homebrew-tap) or
[`install.sh`](https://github.com/EuroZig/git-native-issuez#installsh) there.

## Packages

| Output | |
| --- | --- |
| `packages.<system>.default`, `.full`, `.git-native-issuez` | everything: the terminal UI and the MCP server too |
| `packages.<system>.minimal` | the command line only |
| `apps.<system>.default`, `.minimal` | `nix run` |
| `overlays.default` | `git-native-issuez`, `git-native-issuez-minimal` |

## Updating by hand

```sh
gh release download vX.Y.Z --repo EuroZig/git-native-issuez -p SHA256SUMS
scripts/update.sh X.Y.Z SHA256SUMS
nix flake check
```
