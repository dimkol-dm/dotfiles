# shellcheck shell=bash
#
# gwscli needs a one-time interactive OAuth setup that cannot be scripted:
# `auth setup` blocks on a stdin prompt and `auth login` opens a browser.
# After this function runs, complete the following steps by hand:
#
#   1. Create an OAuth client and download client_secret.json:
#      https://console.cloud.google.com/auth/overview/personal?apis=ws,wsmcp,tasksmcp&clientType=desktop&isAgent=true
#   2. Register the client (answer Y):
#      gwscli auth setup --oauth_client_file=/path/to/client_secret.json
#   3. Sign in (opens a browser):
#      gwscli auth login docs
#   4. Verify:
#      gwscli auth status
#
install_gwscli() {
  local install_dir="${GWSCLI_INSTALL_DIR:-$HOME/.local/bin}"
  local url

  case "$(uname -m)" in
    arm64)  url="https://dl.google.com/workspace-cli/macos_silicon/gwscli" ;;
    x86_64) url="https://dl.google.com/workspace-cli/macos_intel/gwscli" ;;
    *)
      err "gwscli: unsupported architecture $(uname -m)"
      return 1
      ;;
  esac

  info "Installing gwscli -> $install_dir ..."
  mkdir -p "$install_dir" "$HOME/.gwscli"
  curl -fsSL "$url" -o "$install_dir/gwscli"
  curl -fsSL https://dl.google.com/workspace-cli/README.md -o "$HOME/.gwscli/README.md"
  chmod +x "$install_dir/gwscli"
  # Strip the macOS quarantine attribute so the downloaded binary runs.
  xattr -d com.apple.quarantine "$install_dir/gwscli" 2>/dev/null || true
  success "gwscli installed"
}
