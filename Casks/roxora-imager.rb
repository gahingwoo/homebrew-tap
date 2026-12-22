cask "roxora-imager" do
  arch arm: "arm64", intel: "x86_64"

  version "0.2.3"
  sha256 arm:   "ba03379acc10818b0ed6d12319fe0b60b8acaafb805340f2bd1cb839a12f8a55",
         intel: "26e78fb26a81ffd850d3a5b61285c90504e5da684e1c75d198b676642eaed00f"

  url "https://github.com/roxora-os/imager/releases/download/v#{version}/roxora-imager-#{version}-macos-#{arch}.dmg"
  name "Roxora Imager"
  desc "Download, check and write Roxora images for Rockchip boards"
  homepage "https://roxora-os.github.io/roxora-imager/"

  # Written by roxora-os/imager's scripts/bump-cask.mjs. Betas are GitHub
  # pre-releases, which livecheck skips.
  livecheck do
    url :url
    strategy :github_releases
  end

  conflicts_with cask: "roxora-imager@nightly"
  depends_on :macos

  app "Roxora Imager.app"

  # The app isn't notarized yet; without this the first launch is blocked.
  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/Roxora Imager.app"]
  end

  zap trash: [
    "~/Library/Application Support/Roxora Imager",
    "~/Library/Preferences/io.github.roxora-os.imager.plist",
    "~/Library/Saved Application State/io.github.roxora-os.imager.savedState",
  ]
end
