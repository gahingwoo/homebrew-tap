cask "maskrom-studio" do
  arch arm: "arm64", intel: "x86_64"

  version "0.5.4"
  sha256 arm:   "832c3c3203f52d87ef1d8e1acd815cc2120ad62389a8f85d9eae814dd8226d06",
         intel: "59f774e8868697c8cf8daeed1d55ad5ff328e9f6dd2576799478dc2d8548865b"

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
  binary "#{appdir}/Maskrom Studio.app/Contents/Resources/bin/maskrom-studio"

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
