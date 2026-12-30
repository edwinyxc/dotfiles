{ writeShellApplication, coreutils }:

writeShellApplication {
  name = "mkenv";
  runtimeInputs = [ coreutils ];
  text = ''
    template=${./template}
  '' + builtins.readFile ./mkenv.sh;
}
