cask "maskrom-studio" do
  arch arm: "arm64", intel: "x86_64"

  version "0.5.2"
  sha256 arm:   "552e010027dde28f0aa9ec98abb46b124193b54c853a0a267d2c248aba628c48",
         intel: "213ff626cf6d734bbfa8d1d5622c807df66c0d432e2d17aee72bf2349320fda0"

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
