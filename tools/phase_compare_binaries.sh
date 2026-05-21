#!/bin/sh
set -eu

if [ "$#" -lt 10 ]; then
  echo "usage: $0 <old-PHASE-binary> <new-PHASE-binary> <seed> <label> <input> <Niter> <Nthin> <Nburn> -- <PHASE-options...>" >&2
  exit 2
fi

old_bin=$1
new_bin=$2
seed=$3
label=$4
input=$5
niter=$6
nthin=$7
nburn=$8
shift 8

if [ "$1" != "--" ]; then
  echo "missing -- before PHASE options" >&2
  exit 2
fi
shift

if [ "$#" -eq 0 ]; then
  echo "at least one PHASE option bundle argument is required" >&2
  exit 2
fi

repo_root="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
case "$input" in
  /*) ;;
  *) input="${repo_root}/${input}" ;;
esac
test -s "$input"

safe_label="$(printf '%s' "$label" | tr -c '[:alnum:]_.' '_')"
base="/tmp/phase-${safe_label}-${seed}"
old_dir="${base}-old"
new_dir="${base}-new"

run_one() {
  bin=$1
  run_dir=$2
  shift 2

  rm -rf "$run_dir"
  mkdir -p "$run_dir"
  cp "$bin" "$run_dir/PHASE"
  chmod +x "$run_dir/PHASE"

  (
    cd "$run_dir"
    ./PHASE -S"${seed}" "$@" "${input}" phase.out "${niter}" "${nthin}" "${nburn}" \
      >phase.out.stdout \
      2>phase.out.stderr
  )
}

run_one "$old_bin" "$old_dir" "$@"
run_one "$new_bin" "$new_dir" "$@"

"${repo_root}/tools/phase_compare_outputs.sh" "$old_dir" "$new_dir" phase.out
printf 'byte-identical: old=%s new=%s seed=%s label=%s input=%s options=' "$old_bin" "$new_bin" "$seed" "$label" "$input"
printf ' %s' "$@"
printf '\n'
