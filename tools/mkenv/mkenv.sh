usage() {
  echo 'Usage: mkenv [--] [DIRECTORY]'
  echo 'Create a standalone shell.nix, .envrc, .gitignore and requirements.txt.'
  echo 'Default: current directory. Existing files are never replaced.'
}

case ${1-} in
  -h|--help) usage; exit 0 ;;
  --) shift ;;
  -*) usage >&2; exit 2 ;;
esac
if (( $# > 1 )) || [[ -z ${1-.} ]]; then usage >&2; exit 2; fi

dir=${1-.}
files=(shell.nix .envrc .gitignore requirements.txt)
mkdir -p -- "$dir"
for file in "${files[@]}"; do
  if [[ -e "$dir/$file" || -L "$dir/$file" ]]; then
    printf 'mkenv: %s already exists. No files written.\n' "$dir/$file" >&2
    exit 1
  fi
done
set -C
for file in "${files[@]}"; do
  cat "$template/${file#.}" > "$dir/$file"
done
printf 'Created environment in %s\n' "$dir"
printf '  cd -- %q && nix-shell\n' "$dir"
echo '  fhs                 # interactive FHS shell'
echo '  fhs ./program       # run a Linux executable'
echo 'Edit shell.nix to enable optional tools.'
