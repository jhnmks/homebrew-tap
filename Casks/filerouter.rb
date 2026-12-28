cask "filerouter" do
  version "1.3"
  sha256 "7158517a0c0bc56315ad49b6c674777966dbb4bd84704077e338402426cb5438"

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

  # Before the app is deleted (brew uninstall, and brew upgrade, which replaces the old copy):
  # put every file type FileRouter manages back to how it was before FileRouter, so nothing is
  # left pointing at the deleted helper. Choices stay in ~/.config/filerouter. `script:` runs
  # outside Homebrew's sandbox, which would block writing the macOS settings. Harmless if the app
  # was already removed with its own Uninstall button.
  uninstall quit:   "local.filerouter-app",
            script: {
              executable:   "/bin/sh",
              args:         [
                "-c",
                'cli="$1/FileRouter.app/Contents/Helpers/filerouter"; ' \
                '[ -x "$cli" ] || exit 0; ' \
                '"$cli" prepare-uninstall --yes || ' \
                'echo "FileRouter could not put your file types back. ' \
                'Open FileRouter and choose More > Uninstall FileRouter."',
                "filerouter-uninstall",
                appdir.to_s,
              ],
              must_succeed: false,
            }

  zap trash: [
    "~/.config/filerouter",
    "~/Library/Application Support/FileRouter",
  ]

  caveats <<~EOS
    Install:
      FileRouter isn't notarized yet. The first time you open it, macOS blocks it:
      click Done, then System Settings > Privacy & Security > Open Anyway.

    Uninstall:
      brew uninstall --cask filerouter
        puts every file type FileRouter manages back to how it was before FileRouter,
        then removes the app. Your choices stay in ~/.config/filerouter.
      brew uninstall --zap --cask filerouter
        also deletes your choices and FileRouter's history.

    Upgrade:
      brew upgrade --cask filerouter runs the same step first, so your file types go
      back to how they were before FileRouter. Your choices are kept: after upgrading,
      open FileRouter and click Review and Apply to set them again.
  EOS
end
