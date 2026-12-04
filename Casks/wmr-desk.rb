cask "wmr-desk" do
  # renovate: datasource=github-releases depName=qjoly/wmr-explorer-macos
  version "0.1.2"
  sha256 "9849f9bf8b97531a4ad95abaa40a73cdfeca40aa61c6085fe9a33efde15d52f0"

  url "https://github.com/qjoly/wmr-explorer-macos/releases/download/v#{version}/WMRDesk.zip"
  name "WMR Desk"
  desc "Desktop on virtual screens inside a Lenovo Explorer (WMR) headset"
  homepage "https://github.com/qjoly/wmr-explorer-macos"

  depends_on arch: :arm64
  depends_on :macos

  app "WMRDesk/WMRDesk.app"
  binary "#{appdir}/WMRDesk.app/Contents/MacOS/wmr_desk"

  # Not notarized: marked as downloaded, macOS would refuse to run it.
  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/WMRDesk.app"]
  end

  uninstall launchctl: "io.github.wmr-explorer.desk",
            quit:      "io.github.wmr-explorer.desk"

  zap trash: [
    "~/Library/Application Support/WMRDesk",
    "~/Library/Logs/wmr_desk.log",
    "~/Library/Preferences/io.github.wmr-explorer.desk.plist",
  ]

  caveats <<~EOS
    Start it now and at every login, as soon as the headset is plugged in:
      wmr_desk --install-agent
    macOS then asks for Screen Recording and Accessibility: grant both to WMRDesk in
    System Settings > Privacy & Security. It asks again after each upgrade.
  EOS
end
