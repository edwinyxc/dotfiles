{ pkgs ? import <nixpkgs> { config.allowUnfree = true; } }:

let
  inherit (pkgs) lib;
  # Uncomment only what this project needs. Choose one Python environment.
  use = {
    # venv = true;   # python -m venv .venv
    # mamba = true;  # fhs micromamba create -y -n dev -c conda-forge python=3.11 pip
    # After creation, use fhs python ... or enter fhs for an interactive shell.
    # cuda = true;   # WSL GPU driver for prebuilt wheels
    # toolkit = true; # Also include CUDA 12 development tools
    # runlog = true; # runlog train.py --epochs 10
  };

  libs = with pkgs; [
    stdenv.cc.cc.lib zlib
    # glib libGL fontconfig libx11 libxkbcommon freetype dbus
  ];
  tools = with pkgs; [
    # cmake pkg-config
  ] ++ lib.optional (use.venv or false) pkgs.python311
    ++ lib.optional (use.mamba or false) pkgs.micromamba
    ++ lib.optional (use.runlog or false) runlog
    ++ lib.optional (use.toolkit or false) cuda;

  mambaRoot = toString ./. + "/.mamba";
  wslGpu = (use.cuda or false) || (use.toolkit or false);
  cuda = pkgs.cudaPackages_12.cudatoolkit;
  runlog = pkgs.writeShellScriptBin "runlog" ''
    set -eu
    if (( $# == 0 )); then echo 'Usage: runlog SCRIPT.py [ARGS...]' >&2; exit 2; fi
    mkdir -p "$ENV_ROOT/logs"
    log=$(mktemp "$ENV_ROOT/logs/$(basename -- "$1" .py)_$(date +%Y%m%d_%H%M%S)_XXXXXX.log")
    PYTHONUNBUFFERED=1 nohup python "$@" </dev/null >"$log" 2>&1 &
    pid=$!
    printf 'PID=%s\nLOG=%s\n' "$pid" "$log"
    tail --pid="$pid" -f "$log"
    wait "$pid"
  '';

  fhs = pkgs.buildFHSEnv {
    name = "fhs";
    targetPkgs = _: libs ++ tools;
    extraBuildCommands = lib.optionalString wslGpu "mkdir -p $out/usr/lib64/wsl";
    extraBwrapArgs = lib.optional wslGpu "--ro-bind-try /usr/lib/wsl /usr/lib64/wsl";
    profile = lib.optionalString wslGpu ''
      export LD_LIBRARY_PATH="/usr/lib/wsl/lib:$LD_LIBRARY_PATH"
    '' + lib.optionalString (use.mamba or false) ''
      if [[ -x "$MAMBA_ROOT_PREFIX/envs/dev/bin/python" ]]; then
        activation=$(micromamba shell activate -s bash -p "$MAMBA_ROOT_PREFIX/envs/dev") || exit 1
        eval "$activation" || exit 1
      fi
    '' + lib.optionalString (use.venv or false) ''
      if [[ -f "$ENV_ROOT/.venv/bin/activate" ]]; then
        source "$ENV_ROOT/.venv/bin/activate"
      fi
    '';
    runScript = pkgs.writeShellScript "fhs-run" ''
      if (( $# == 0 )); then set -- bash -i; fi
      exec "$@"
    '';
  };
in
assert lib.assertMsg (!((use.venv or false) && (use.mamba or false)))
  "Choose either venv or mamba.";
pkgs.mkShellNoCC ({
  packages = [ fhs pkgs.nix-ld ] ++ tools;
  ENV_ROOT = toString ./.;
  NIX_LD = pkgs.stdenv.cc.bintools.dynamicLinker;
  NIX_LD_LIBRARY_PATH = lib.optionalString wslGpu "/usr/lib/wsl/lib:" + lib.makeLibraryPath libs;
} // lib.optionalAttrs (use.mamba or false) {
  MAMBA_ROOT_PREFIX = mambaRoot;
  CONDA_ENVS_PATH = "${mambaRoot}/envs";
  CONDA_PKGS_DIRS = "${mambaRoot}/pkgs";
} // lib.optionalAttrs (use.venv or false) {
  shellHook = ''
    if [[ -f "$ENV_ROOT/.venv/bin/activate" ]]; then
      source "$ENV_ROOT/.venv/bin/activate"
    fi
  '';
} // lib.optionalAttrs (use.toolkit or false) {
  CUDA_PATH = "${cuda}";
  CUDA_HOME = "${cuda}";
})
