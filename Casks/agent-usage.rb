# Written by scripts/brew-release.sh in the agent-usage-tray repo; edit it there.
cask "agent-usage" do
  version "0.2.0"
  sha256 "bdbdfcbe2eaa861a8b53323fba98760fc6d5aaed138482c711be58d1bd662839"

  url "https://github.com/Fuabioo/agent-usage-tray/releases/download/v#{version}/Agent-Usage-#{version}-arm64.zip"
  name "Agent Usage"
  desc "Usage and pace of AI coding agents: menu bar app and CLI"
  homepage "https://github.com/Fuabioo/agent-usage-tray"

  depends_on arch: :arm64
  depends_on macos: :ventura

  app "Agent Usage.app"
  binary "#{appdir}/Agent Usage.app/Contents/MacOS/agent-usage"

  # The app is ad-hoc signed and not notarized, so macOS blocks it while it carries this flag.
  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/Agent Usage.app"]
  end

  uninstall quit: "dev.fuabioo.AgentUsageMenuBar"

  zap trash: [
    "~/.cache/agent-usage",
    "~/.config/agent-usage",
    "~/Library/Preferences/dev.fuabioo.AgentUsageMenuBar.plist",
  ]

  caveats <<~EOS
    Agent Usage is not notarized by Apple. This cask removes the macOS quarantine
    flag from the app it installs, and from nothing else.
  EOS
end
