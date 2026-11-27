cask "c0re100-qbittorrent" do
  version "5.2.4.10"
  sha256 "992313bf75509dbc1435a90bedf659921b54b1999e86f0247651c746112f7098"
  url "https://github.com/c0re100/qBittorrent-Enhanced-Edition/releases/download/release-5.2.4.10/qBittorrent-Enhanced-Edition-release-5.2.4.10-macOS-universal.dmg"
  name "qBittorrent Enhanced Edition"
  desc "Bittorrent client"
  homepage "https://github.com/c0re100/qBittorrent-Enhanced-Edition"
  depends_on macos: :ventura
  app "qBittorrent.app"
end
