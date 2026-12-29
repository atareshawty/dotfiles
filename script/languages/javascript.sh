#!/opt/homebrew/bin/bash

if ! command -v fnm 2>&1 >/dev/null; then
  echo "${BASH_SOURCE[0]}: fnm not installed, cannot manage javascript installation" >&2
  exit 0
fi

latest_node_version=$(fnm list-remote --sort desc 2>/dev/null | awk '!/-/ { print $1; exit }')

# Check if the latest version is already installed
if fnm list | awk '{ print $2 }' | grep -Fxq -- "$latest_node_version"; then
  echo "${BASH_SOURCE[0]}: Node.js version $latest_node_version is already installed, skipping"
else
  echo "${BASH_SOURCE[0]}: Installing Node.js version $latest_node_version"
  fnm install "$latest_node_version"
fi

# Global npm packages for the Neovim language servers:
#   @vtsls/language-server       -> vtsls (TypeScript and JavaScript)
#   vscode-langservers-extracted -> vscode-eslint-language-server (ESLint)
# Global packages belong to one Node.js version, so install them in each fnm version.
# Skip "system", because it is not managed by fnm.
global_packages=(@vtsls/language-server vscode-langservers-extracted)

for node_version in $(fnm list | awk '$2 != "system" { print $2 }'); do
  missing=()
  for package in "${global_packages[@]}"; do
    if ! fnm exec --using="$node_version" npm ls --global --depth=0 "$package" >/dev/null 2>&1; then
      missing+=("$package")
    fi
  done

  if [ ${#missing[@]} -eq 0 ]; then
    echo "${BASH_SOURCE[0]}: Node.js $node_version has all global packages, skipping"
  else
    echo "${BASH_SOURCE[0]}: Installing ${missing[*]} in Node.js $node_version"
    fnm exec --using="$node_version" npm install --global "${missing[@]}"
  fi
done
