require "time"

class TalosctlOidc < Formula
  desc "OIDC certificate exchange server and client for Talos Linux"
  homepage "https://github.com/qjoly/talosctl-oidc"
  # renovate: datasource=github-releases depName=qjoly/talosctl-oidc
  version "0.1.3"
  url "https://github.com/qjoly/talosctl-oidc/archive/refs/tags/v#{version}.tar.gz"
  sha256 "916e43aa9579ef40d9c223ef77d64d9e51141eeecdd77ad074a748a5628fda2a"
  license "MIT"
  head "https://github.com/qjoly/talosctl-oidc.git", branch: "main"

  depends_on "go" => :build

  def install
    commit = build.head? ? Utils.git_head : version
    ldflags = %W[
      -s -w
      -X main.version=#{version}
      -X main.commit=#{commit}
      -X main.date=#{Time.now.utc.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags: ldflags)
  end

  test do
    system "#{bin}/talosctl-oidc", "--help"
  end
end
