#!/bin/bash

cd "$(dirname "$0")" || exit 1

# Define the src directory
src_directory="./src"

# Kept separate from ./fetch: a full clone (not --depth 1) so `git pull` below works.
fetch_mpv() {
  local url="https://github.com/mpv-player/mpv.git"
  rm -rf src/mpv
  git -C src clone --single-branch --no-tags "${url}"
}

# Everything else comes from ./fetch, so upstream URL/version changes apply here too.
pids=()
for pkg in libplacebo libunibreak opus libdvdread libbluray x265; do
  ./fetch "${pkg}" &
  pids+=($!)
done

fetch_mpv &
pids+=($!)

wait "${pids[@]}"

# Iterate through each subdirectory
for dir in "${src_directory}"/*; do
  if [[ -d "${dir}" ]]; then
    if [[ -d "${dir}/.git" ]]; then
      echo "Updating ${dir}"
      git -C "${dir}" pull --force
    else
      echo "${dir} is not a Git repository"
    fi
  fi
done


if [[ -d "${ZSH_COMPLETIONS}/_mpv" ]]; then
  rm -rf "${ZSH_COMPLETIONS}/_mpv"
fi

cp "${src_directory}"/mpv/etc/_mpv.zsh "${ZSH_COMPLETIONS}"/_mpv
