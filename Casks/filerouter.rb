cask "filerouter" do
  version "1.2"
  sha256 "bc65ef0dd95b29231b3f0eb01cde4315df10dc76908ef5a7d758c91addd33a9c"

  url "https://github.com/jhnmks/FileRouter/releases/download/v#{version}/FileRouter-#{version}.zip"
  name "FileRouter"
  desc "Choose which app opens each kind of file, including files without an extension"
  homepage "https://github.com/jhnmks/FileRouter"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on macos: :tahoe

  app "FileRouter.app"

  uninstall quit: "local.filerouter-app"

  zap trash: [
    "~/.config/filerouter",
    "~/Library/Application Support/FileRouter",
  ]

  caveats <<~EOS
    FileRouter isn't notarized yet. The first time you open it, macOS blocks it:
    click Done, then System Settings > Privacy & Security > Open Anyway.

    Before `brew uninstall --cask filerouter`, open FileRouter and choose
    More (…) > Uninstall FileRouter… so every file type goes back to how it was.
    Otherwise files without an extension stop opening until you pick an app for them.
  EOS
end
