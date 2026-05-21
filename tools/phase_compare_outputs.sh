#!/bin/sh
set -eu

if [ "$#" -ne 3 ]; then
  echo "usage: $0 <old-run-dir> <new-run-dir> <output-prefix>" >&2
  exit 2
fi

old_dir=${1%/}
new_dir=${2%/}
prefix=$3

for suffix in "" "_freqs" "_hbg" "_monitor" "_probs"; do
  cmp "${old_dir}/${prefix}${suffix}" "${new_dir}/${prefix}${suffix}"
done

for suffix in "_recom" "_hotspot" "_signif" "_sample" "_pairs"; do
  if [ -e "${old_dir}/${prefix}${suffix}" ] || [ -e "${new_dir}/${prefix}${suffix}" ]; then
    cmp "${old_dir}/${prefix}${suffix}" "${new_dir}/${prefix}${suffix}"
  fi
done

cmp "${old_dir}/${prefix}.stdout" "${new_dir}/${prefix}.stdout"
cmp "${old_dir}/${prefix}.stderr" "${new_dir}/${prefix}.stderr"
