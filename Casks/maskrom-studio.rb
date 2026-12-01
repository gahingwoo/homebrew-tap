cask "maskrom-studio" do
  arch arm: "arm64", intel: "x86_64"

  version "0.2.4"
  sha256 arm:   "e871a5d8d72766365d7fdd27d4f43f693ebd7422a934628ff4182643467368b3",
         intel: "a7956c1bb59e45e93146a4d4c2bcd8b1a6684f7d49af529fdaa49800366a19a1"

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
