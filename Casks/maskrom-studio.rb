cask "maskrom-studio" do
  arch arm: "arm64", intel: "x86_64"

  version "0.2.0"
  sha256 arm:   "165a357a29ae2b8bbf1f6232c150577e7e107cbb0bf5301bc709087d65689eaf",
         intel: "5deb6970c00741eefe36e0c0a972ebc09a9073b28f15f8bc01a9d32f31691048"

  url "https://github.com/gahingwoo/maskrom-studio/releases/download/v#{version}/maskrom-studio-#{version}-macos-#{arch}.dmg"
  name "Maskrom Studio"
  desc "Install and restore systems and UEFI firmware on Rockchip boards"
  homepage "https://github.com/gahingwoo/maskrom-studio"

  livecheck do
    url :url
    strategy :github_latest
  end

  conflicts_with cask: ["maskrom-studio@beta", "maskrom-studio@nightly"]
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
