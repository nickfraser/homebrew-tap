class PodmanComposeHost < Formula
  include Language::Python::Virtualenv

  desc "Compose implementation with an externally managed Podman"
  homepage "https://github.com/containers/podman-compose"
  url "https://files.pythonhosted.org/packages/1f/80/a6ada19562b12ed466dac5c3e02aef5ed7c8d0881864d80e0d94d0dc71f5/podman_compose-1.6.0.tar.gz"
  sha256 "c83fd9bcbaa635100d581ce52a7a4b712ee0d457481232aff392efe3ebc5a217"
  license "GPL-2.0-only"

  depends_on arch: :x86_64
  depends_on "libyaml"
  depends_on :linux
  depends_on "python@3.14"

  conflicts_with "podman-compose", because: "both install a podman-compose executable"

  resource "python-dotenv" do
    url "https://files.pythonhosted.org/packages/82/6c/4ad2b1fd498588b670e69dede1e18e9e12674789105b7bf0e373abbd06f2/python_dotenv-1.2.5.tar.gz"
    sha256 "1167a9181eac99aaee333b23145ef2c9c4f616bb079738aa7f4ccd2bbcaac245"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/e8/84/61687654a726c5a28b92f74c70745ee9bf769167e0222135399fe183abbe/pyyaml-6.0.5.tar.gz"
    sha256 "0a4ff1cc504d5eb9d6b29df2b701379809d9a98a6d30c09a0ae135feb9b3b5f4"
  end

  def install
    virtualenv_install_with_resources
  end

  def caveats
    <<~EOS
      This formula does not install Podman. Provide a compatible podman executable
      on PATH through your operating system or another package manager.
    EOS
  end

  test do
    podman = testpath/"podman"
    log = testpath/"podman.log"
    podman.write <<~SH
      #!/bin/sh
      printf '%s\n' "$*" >> "$PODMAN_LOG"
      case "$1" in
        --version)
          printf '%s\n' 'podman version 5.0.0'
          ;;
        ps)
          printf '%s\n' '[]'
          ;;
      esac
    SH
    podman.chmod 0755

    ENV["PODMAN_LOG"] = log.to_s
    ENV.prepend_path "PATH", testpath

    (testpath/"compose.yml").write <<~YAML
      services:
        test:
          image: busybox:latest
    YAML

    system bin/"podman-compose", "up", "--pull", "never", "--no-start"

    assert_path_exists log
    commands = log.read
    assert_match(/^--version\s*$/, commands)
    assert_match(/^ps\b/, commands)
    assert_match(/^create\b/, commands)
  end
end
