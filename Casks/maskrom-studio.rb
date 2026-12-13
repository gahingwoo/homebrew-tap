cask "maskrom-studio" do
  arch arm: "arm64", intel: "x86_64"

  version "0.3.0"
  sha256 arm:   "0b62f81c94bb73b6b1f7f0501fcf02a51465aaefde2b48076a1916d6ca6c4e8f",
         intel: "cfd74830a924a40d574cdb08b6ac1e4bda219c2acc55f43a13ed5587e5e1fb99"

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
