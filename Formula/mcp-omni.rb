class McpOmni < Formula
  desc "MCP server for Omni Talos cluster management — native gRPC, no omnictl dependency"
  homepage "https://github.com/qjoly/mcp-omni"
  # renovate: datasource=github-releases depName=qjoly/mcp-omni
  version "0.1.3"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/qjoly/mcp-omni/releases/download/v#{version}/mcp-omni-darwin-arm64"
      sha256 "312a8a75c5324d904bd1b591040ab544fce8433715e93d7a528ed2a71cb00ba4"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/qjoly/mcp-omni/releases/download/v#{version}/mcp-omni-linux-amd64"
      sha256 "d3fae5724414b235d9c1cb1525d633effa7ed66c62d3daf6e3dfe51acd220551"
    end
  end

  def install
    binary = Dir["mcp-omni-*"].first
    # Raw release assets are downloaded without the executable bit.
    chmod 0755, binary
    bin.install binary => "mcp-omni"
  end

  test do
    # mcp-omni is a stdio MCP server; just verify it starts and fails gracefully without env vars
    output = shell_output("#{bin}/mcp-omni 2>&1", 1)
    assert_match(/OMNI_ENDPOINT|mcp|error/i, output)
  end
end
