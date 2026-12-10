cask "maskrom-studio" do
  arch arm: "arm64", intel: "x86_64"

  version "0.2.8"
  sha256 arm:   "3a55c8881e3c03257729a4d5a368076c33293bc2af12aba714e9e47ba307ae7f",
         intel: "6060aca189569c9cc0ec467c0cc40cdf12ac7589eda0cc0b12272db0b226c500"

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
