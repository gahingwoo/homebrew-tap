cask "maskrom-studio" do
  arch arm: "arm64", intel: "x86_64"

  version "0.2.5"
  sha256 arm:   "d90c6f573de062800a5ac1d0261b3c18df71f1ba19887738d6ef7a138a9229e4",
         intel: "f4ab717d2a957b39bdb2ab054131b0f2d0b0e920a255e8068b6d911ee2c4b8c8"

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
