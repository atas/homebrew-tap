# nazar for Linux: the TPM SSH agent and its CLI, a preview. Rendered by
# `scripts/release-linux.sh formula` from packaging/homebrew/nazar-linux.rb.in
# in the nazar repository; edit the template, not the rendered formula. It is
# not named nazar because a formula named nazar would win over the macOS cask.
class NazarLinux < Formula
  desc "SSH agent with TPM keys and per-key caller rules (Linux preview)"
  homepage "https://github.com/atas/nazar"
  version "0.1.10"
  license "Apache-2.0"

  depends_on :linux

  on_intel do
    url "https://github.com/atas/nazar/releases/download/v0.1.10/nazar-0.1.10-linux-amd64.tar.gz"
    sha256 "a6cb8aba2411bbc4bc990cb2267a427251c6580f35e01636789777ee6195bebd"
  end

  on_arm do
    url "https://github.com/atas/nazar/releases/download/v0.1.10/nazar-0.1.10-linux-arm64.tar.gz"
    sha256 "fde6fbb14fbdb5570a509cd7d2a97610ca4e9a5a1ad35a9c6d67eb53a74f41d1"
  end

  def install
    bin.install "nazar", "nazar-agent"
    bin.install_symlink "nazar" => "nazar-sign-git"
    bin.install_symlink "nazar" => "git-credential-nazar"
  end

  # A formula can't run sudo or start a service, so these are the user's to
  # run. nazar-agent runs as its own system user, so the sudo line is also
  # the upgrade; `nazar install --no-links` is once per user.
  def caveats
    <<~EOS
      nazar on Linux is a preview: not yet verified on real hardware.

      Run this after this install and after every upgrade:
        sudo #{opt_bin}/nazar install --system
      It runs that file as root. Homebrew checked the tarball's sha256, so run it now; if a
      program prints that line later, check the file against the release's SHA256SUMS first.

      Then run this once, as yourself:
        nazar install --no-links

      Coming from 0.1.6, stop the old agent before the sudo line, and read the steps:
        systemctl --user disable --now nazar-agent.service
        https://github.com/atas/nazar/blob/main/docs/CLI.md#linux

      Point ssh at the agent (~/.ssh/config):
        IdentityAgent ~/.nazar/run/agent.sock
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/nazar version")
  end
end
