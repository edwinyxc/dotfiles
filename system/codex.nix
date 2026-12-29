{ stdenvNoCC, fetchurl, lib }:

# Keep the native CLI and its sibling helpers together without requiring Node.
stdenvNoCC.mkDerivation rec {
  pname = "codex";
  version = "0.174.0";

  src = fetchurl {
    url = "https://registry.npmjs.org/@openai/codex/-/codex-${version}-linux-x64.tgz";
    hash = "sha512-QLkH+KleMFfkEZpVojdhbJkjSKpVi01CHu43KM8aeQ/prbp+6q1184cs061kFRdpSVI94xnKG85+iVfXAj0L8Q==";
  };

  dontConfigure = true;
  dontBuild = true;
  dontFixup = true;
  installPhase = ''
    runHook preInstall
    mkdir -p "$out/bin" "$out/libexec"
    cp -R vendor/x86_64-unknown-linux-musl "$out/libexec/codex"
    ln -s "$out/libexec/codex/bin/codex" "$out/bin/codex"
    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    HOME="$TMPDIR" "$out/bin/codex" --version | grep -Fx "codex-cli ${version}"
  '';

  meta = {
    mainProgram = "codex";
    license = lib.licenses.asl20;
    platforms = [ "x86_64-linux" ];
  };
}
