#!/bin/sh
set -eu

if [ "$#" -lt 11 ]; then
  echo "usage: $0 <old-PHASE-binary> <new-PHASE-binary> <runs> <seed> <label> <input> <Niter> <Nthin> <Nburn> -- <PHASE-options...>" >&2
  exit 2
fi

old_bin=$1
new_bin=$2
runs=$3
seed=$4
label=$5
input=$6
niter=$7
nthin=$8
nburn=$9
shift 9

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
times_file="/tmp/phase-benchmark-${safe_label}-${seed}.tsv"
old_times="${times_file}.old"
new_times="${times_file}.new"

run_one() {
  side=$1
  bin=$2
  run=$3
  shift 3
  run_dir="/tmp/phase-benchmark-${safe_label}-${side}-${seed}-${run}"

  rm -rf "$run_dir"
  mkdir -p "$run_dir"
  cp "$bin" "$run_dir/PHASE"
  chmod +x "$run_dir/PHASE"

  (
    cd "$run_dir"
    /usr/bin/time -p sh -c 'exec "$@" >phase.out.stdout 2>phase.out.stderr' \
      sh ./PHASE -S"${seed}" "$@" "${input}" phase.out "${niter}" "${nthin}" "${nburn}" \
      2>phase.out.time
  )

  awk '$1 == "real" { print $2 }' "$run_dir/phase.out.time"
}

median_from_file() {
  file=$1
  sort -n "$file" | awk '
    { values[NR] = $1 }
    END {
      if (NR == 0) exit 1
      if (NR % 2 == 1) print values[(NR + 1) / 2]
      else print (values[NR / 2] + values[NR / 2 + 1]) / 2
    }'
}

: > "$times_file"
: > "$old_times"
: > "$new_times"

run_one old "$old_bin" warmup "$@" >/dev/null
run_one new "$new_bin" warmup "$@" >/dev/null

i=1
while [ "$i" -le "$runs" ]; do
  if [ $((i % 2)) -eq 1 ]; then
    old_real="$(run_one old "$old_bin" "$i" "$@")"
    new_real="$(run_one new "$new_bin" "$i" "$@")"
  else
    new_real="$(run_one new "$new_bin" "$i" "$@")"
    old_real="$(run_one old "$old_bin" "$i" "$@")"
  fi

  printf '%s\t%s\t%s\t%s\n' "$i" old "$label" "$old_real" >> "$times_file"
  printf '%s\t%s\t%s\t%s\n' "$i" new "$label" "$new_real" >> "$times_file"
  printf '%s\n' "$old_real" >> "$old_times"
  printf '%s\n' "$new_real" >> "$new_times"
  printf 'run=%s label=%s old_real=%s new_real=%s\n' "$i" "$label" "$old_real" "$new_real"
  i=$((i + 1))
done

old_median="$(median_from_file "$old_times")"
new_median="$(median_from_file "$new_times")"

printf 'median label=%s seed=%s old=%s new=%s raw=%s input=%s options=' "$label" "$seed" "$old_median" "$new_median" "$times_file" "$input"
printf ' %s' "$@"
printf '\n'
