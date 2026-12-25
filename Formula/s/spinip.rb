# typed: false
class Spinip < Formula
  desc "Speed-pin the fastest edge IPs to your /etc/hosts — a zero-daemon Zig CLI."
  homepage "https://github.com/spinip/spinip"
  version "0.5.0"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/spinip/spinip/releases/download/v0.5.0/spinip-0.5.0-aarch64-macos.tar.xz"
      sha256 "83be6763d6a84df9f8dcc31d5e26f05880f5b66b8a422c67221caf1c839823f5"
    else
      url "https://github.com/spinip/spinip/releases/download/v0.5.0/spinip-0.5.0-x86_64-macos.tar.xz"
      sha256 "d7a1ed49ab375703a20c8f41f943e421f6a00c6f159974e3594e42a17e199e52"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/spinip/spinip/releases/download/v0.5.0/spinip-0.5.0-aarch64-linux-gnu.tar.xz"
      sha256 "6de047277a64c35e7faf91e207e086c9d46f5d237d5fdeab0b046a0418593a2e"
    else
      url "https://github.com/spinip/spinip/releases/download/v0.5.0/spinip-0.5.0-x86_64-linux-gnu.tar.xz"
      sha256 "5da005db1c0f778716ac010b3ba847c8dcb89e3ef35687395bc758459deb4946"
    end
  end

  def install
    # 归档里是 spinip-0.3.0-<target>/spinip；Homebrew 会剥掉 tarball 的顶层目录，
    # 两种布局都认（不剥时是 */spinip，剥了就是 spinip）
    bin.install Dir["spinip", "*/spinip"].first
  end
end
