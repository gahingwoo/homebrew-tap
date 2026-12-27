cask "maskrom-studio" do
  arch arm: "arm64", intel: "x86_64"

  version "0.5.1"
  sha256 arm:   "6afebc6306321f231dfc17755973a4a50fb73e0ee3f9f0048f10b7ccfa1b84f2",
         intel: "2dee2fb7b826cf163d38c7288353a9755443cc3e5c7d33414fd90c66f473ff1e"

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
