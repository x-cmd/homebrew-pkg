# typed: false
class Resvg < Formula
  desc "SVG renderer — rasterizes SVG to PNG/PDF; a Rust core with shims for several hosts."
  homepage "https://github.com/linebender/resvg"
  version "1.0.0-dev"
  license "Apache-2.0 OR MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/x-cmd-pkgbuild/resvg/releases/download/v1.0.0-dev/darwin.arm64.0.tar.xz"
      sha256 "49cf5f9c23a3503312fcc9b5c1b689eab1b24709325ebf8e1c4754e8c7e143e8"
    else
      url "https://github.com/x-cmd-pkgbuild/resvg/releases/download/v1.0.0-dev/darwin.x64.0.tar.xz"
      sha256 "6ae8f6f757414e81cd2949039457ca0d7c7ce7c8a7b024a10232c2e5e6011ab5"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/x-cmd-pkgbuild/resvg/releases/download/v1.0.0-dev/linux.arm64.0.tar.xz"
      sha256 "3336f4b00f506ade8bf6167934bba993162a1c6cfb6ce6fa5db30ba37f4d22a8"
    else
      url "https://github.com/x-cmd-pkgbuild/resvg/releases/download/v1.0.0-dev/linux.x64.0.tar.xz"
      sha256 "319a226484c67a3d4ab19a34ac856ac4eff723921463060ba26dbaca7eb9a53c"
    end
  end

  bottle do
    sha256 cellar: :any, arm64_sequoia: "3eee770d0c131df90cc32f8386a68280bdadfc6a85afa653b8644baa9f69fba2"
    root_url "https://github.com/x-cmd/homebrew-pkg/releases/download/v1.0.0-dev"
  end

  def install
    bin.install Dir["bin/*"]
    include.install Dir["include/*"]
    lib.install Dir["lib/*"]
    Dir["lib.duckdb/*"].each do |f|
      d = prefix/"lib/duckdb/extensions"
      d.mkpath
      d.install f
    end
    Dir["lib.lua/*"].each do |f|
      d = prefix/"lib/lua/5.4"
      d.mkpath
      d.install f
    end
    Dir["lib.node/*"].each do |f|
      d = prefix/"lib/node"
      d.mkpath
      d.install f
    end
    Dir["lib.python/*"].each do |f|
      d = prefix/"lib/python3/site-packages"
      d.mkpath
      d.install f
    end
    Dir["lib.shell/*"].each do |f|
      d = prefix/"lib/x-cmd"
      d.mkpath
      d.install f
    end
    Dir["lib.sqlite/*"].each do |f|
      d = prefix/"lib/sqlite"
      d.mkpath
      d.install f
    end
  end
end
