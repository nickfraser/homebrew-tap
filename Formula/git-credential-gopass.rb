class GitCredentialGopass < Formula
  desc "Git credential helper backed by gopass"
  homepage "https://github.com/gopasspw/git-credential-gopass"
  url "https://github.com/gopasspw/git-credential-gopass/releases/download/v1.18.2/git-credential-gopass-1.18.2-linux-amd64.tar.gz"
  sha256 "ae06b5c42949a98d95571ffe1a9d0deb6e408dee29e811f369ffd6c67012f66e"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on arch: :x86_64
  depends_on "gnupg"
  depends_on :linux

  def install
    bin.install "git-credential-gopass"
  end

  def caveats
    <<~EOS
      Initialize and configure a gopass password store before using this helper.
      Then enable it for Git with:
        git-credential-gopass configure --global
    EOS
  end

  test do
    assert_path_exists bin/"git-credential-gopass"
  end
end
