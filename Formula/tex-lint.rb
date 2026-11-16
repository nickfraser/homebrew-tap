class TexLint < Formula
  desc "Semantic source wrapping for LaTeX with externally managed latexindent"
  homepage "https://github.com/nickfraser/tex-lint"
  url "https://github.com/nickfraser/tex-lint/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "431e7d1b962562e84feee01bb4b71c8241fb8d44866a15df9cbda14732a5a7aa"

  depends_on arch: :x86_64
  depends_on :linux

  def install
    libexec.install "bin", "lib", "libexec"
    bin.install_symlink libexec/"bin/tex-lint"
  end

  def caveats
    <<~EOS
      Provide Perl 5.32 or newer on PATH and the Perl-script distribution of
      latexindent, including its Perl modules and defaultSettings.yaml.
      latexindent's dependencies must be available to the Perl running tex-lint.

      Check your runtime environment after installation:
        tex-lint --doctor

      Select a backend with --latexindent /path/to/latexindent.pl or LATEXINDENT.
    EOS
  end

  test do
    assert_match "tex-lint #{version}", shell_output("#{bin}/tex-lint --version")
    assert_match "Usage: tex-lint", shell_output("#{bin}/tex-lint --help")

    output = shell_output("#{bin}/tex-lint --doctor --latexindent #{testpath}/missing-latexindent.pl", 2)
    assert_match "FAIL latexindent: latexindent is unavailable", output
    assert_match "Dependency checks failed.", output
  end
end
