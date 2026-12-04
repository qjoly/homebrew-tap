class Kpil < Formula
  desc "Spin up a GitHub Copilot CLI container with a read-only (no-secrets) kubeconfig"
  homepage "https://github.com/qjoly/kpil"
  # renovate: datasource=github-releases depName=qjoly/kpil
  version "0.2.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/qjoly/kpil/releases/download/v#{version}/kpil_#{version}_darwin_arm64.tar.gz"
      sha256 "232b242b98a6aa9f143d1a5882378d4123eee6460144e5d4dafea5359e73117c"
    end

    on_intel do
      url "https://github.com/qjoly/kpil/releases/download/v#{version}/kpil_#{version}_darwin_amd64.tar.gz"
      sha256 "f3e43d5f2c992cb9167b09bb9470ab26a0f14d019f371925dcaa948c12d54320"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/qjoly/kpil/releases/download/v#{version}/kpil_#{version}_linux_arm64.tar.gz"
      sha256 "4490cb5fcc2d7a0fa450c6a901d3a635efee0cc32dfb86563ff8ad9c536d044b"
    end

    on_intel do
      url "https://github.com/qjoly/kpil/releases/download/v#{version}/kpil_#{version}_linux_amd64.tar.gz"
      sha256 "dede71902a855ecae012c6e0845eac8ab81f938891905a110f34278c232a6014"
    end
  end

  def install
    bin.install "kpil"
  end

  test do
    assert_match "kpil", shell_output("#{bin}/kpil --help 2>&1")
  end
end
