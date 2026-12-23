cask "maskrom-studio" do
  arch arm: "arm64", intel: "x86_64"

  version "0.4.1"
  sha256 arm:   "27fcbfbbd60abec0372332bf304f605fdbe37f1876200e8651930a8e1ba954c9",
         intel: "e967b3414f388c032b158e4fbcbcbeac7ef66f7479c4cc1e26739b99109830eb"

  url "https://github.com/gahingwoo/maskrom-studio/releases/download/v#{version}/maskrom-studio-#{version}-macos-#{arch}.dmg"
  name "Maskrom Studio"
  desc "Install and restore systems and UEFI firmware on Rockchip boards"
  homepage "https://github.com/gahingwoo/maskrom-studio"

  livecheck do
    url :url
    strategy :github_latest
  end

  conflicts_with cask: [
    "maskrom-studio@beta",
    "maskrom-studio@nightly",
  ]
  depends_on :macos

  app "Maskrom Studio.app"

  # The app isn't notarized yet; without this the first launch is blocked.
  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/Maskrom Studio.app"]
  end

  zap trash: [
    "~/Library/Application Support/Maskrom Studio",
    "~/Library/Preferences/com.gahingwoo.MaskromStudio.plist",
    "~/Library/Saved Application State/com.gahingwoo.MaskromStudio.savedState",
  ]
end
