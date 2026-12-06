# One flavor of git-native-issuez, from its release archive for this
# system: the binaries are static (musl on Linux) and run as built.
{
  lib,
  stdenvNoCC,
  fetchurl,
  sources,
  flavor ? "full",
}:

let
  system = stdenvNoCC.hostPlatform.system;
  archive =
    sources.${flavor}.${system} or (throw "git-native-issuez: no ${flavor} release for ${system}");
in
stdenvNoCC.mkDerivation {
  pname = "git-native-issuez" + lib.optionalString (flavor != "full") "-${flavor}";
  inherit (sources) version;

  src = fetchurl { inherit (archive) url sha256; };

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;
  dontPatchELF = true;

  # The archive is laid out like a prefix: bin/ with git-issue and its
  # git-issue-<command> entry points, man pages, completions and docs.
  installPhase = ''
    runHook preInstall
    mkdir -p $out
    cp -R bin share $out/
    runHook postInstall
  '';

  meta = {
    description =
      "Distributed issue tracking embedded in Git"
      + lib.optionalString (flavor != "full") " (${flavor}: no terminal UI, no MCP server)";
    homepage = "https://github.com/EuroZig/git-native-issuez";
    changelog = "https://github.com/EuroZig/git-native-issuez/releases/tag/v${sources.version}";
    license = lib.licenses.mit;
    mainProgram = "git-issue";
    platforms = builtins.attrNames sources.${flavor};
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
