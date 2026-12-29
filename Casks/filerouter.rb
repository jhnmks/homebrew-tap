cask "filerouter" do
  version "1.4"
  sha256 "3d13918e8579af21549152532f59c1dd04bb9065423309c972ef737eefef76da"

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
  # outside Homebrew's sandbox, which would block writing the macOS settings.
  # prepare-uninstall exits 1 only if a file type would still open with FileRouter Helper (or that
  # can't be checked); must_succeed then stops Homebrew before the app is deleted (review 2, C2).
  # Needs FileRouter 1.4 or later (1.3 had no exit codes for this).
  uninstall quit:   "local.filerouter-app",
            script: {
              executable:   "/bin/sh",
              args:         [
                "-c",
                'cli="$1/FileRouter.app/Contents/Helpers/filerouter"; ' \
                'if [ ! -x "$cli" ]; then ' \
                'echo "FileRouter is not in $1, so Homebrew will not delete it. File types are unchanged."; ' \
                "exit 0; fi; " \
                'exec "$cli" prepare-uninstall --yes',
                "filerouter-uninstall",
                appdir.to_s,
              ],
              must_succeed: true,
            }

  zap trash: [
    "~/.config/filerouter",
    "~/Library/Application Support/FileRouter",
    "~/Library/Preferences/local.filerouter-app.plist",
  ]

  caveats <<~EOS
    Install:
      FileRouter isn't notarized yet. The first time you open it, macOS blocks it:
      click Done, then System Settings > Privacy & Security > Open Anyway.

    Uninstall:
      brew uninstall --cask filerouter
        puts the file types FileRouter manages back to how they were before FileRouter
        (types another app changed since are left alone), then removes the app.
        Your choices stay in ~/.config/filerouter. If a type would still open with
        FileRouter Helper, Homebrew stops and FileRouter stays installed; the message
        says what to do.
      brew uninstall --zap --cask filerouter
        also deletes your choices, FileRouter's history and its preferences.

    Upgrade:
      brew upgrade --cask filerouter runs the same step first, so your file types go
      back to how they were before FileRouter. Your choices are kept: after upgrading,
      open FileRouter and click Review and Apply to set them again. macOS may ask you
      to allow the new version once more (Privacy & Security > Open Anyway).
  EOS
end
