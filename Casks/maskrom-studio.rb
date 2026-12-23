cask "maskrom-studio" do
  arch arm: "arm64", intel: "x86_64"

  version "0.4.0"
  sha256 arm:   "4974ad83f9ee1388d035cb19363c7c707571a34231331107c5fbf12e73222d46",
         intel: "d81a32cde1b14583cb341df6d7b5914853ec76cb7e3b0c2a08e604e37c94fff7"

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
