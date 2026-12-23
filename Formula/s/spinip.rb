# typed: false
class Spinip < Formula
  desc "Speed-pin the fastest edge IPs to your /etc/hosts — a zero-daemon Zig CLI."
  homepage "https://github.com/spinip/spinip"
  version "0.3.0"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/spinip/spinip/releases/download/v0.3.0/spinip-0.3.0-aarch64-macos.tar.xz"
      sha256 "2360aa3870c78abb98f2c616f0e5446c8940b4a2e51d24a25e30415df34a01e6"
    else
      url "https://github.com/spinip/spinip/releases/download/v0.3.0/spinip-0.3.0-x86_64-macos.tar.xz"
      sha256 "c7ee76aafc82a3aceb24c626e9a87db99beef4f3593fd8ff37d96e8437f2a144"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/spinip/spinip/releases/download/v0.3.0/spinip-0.3.0-aarch64-linux-gnu.tar.xz"
      sha256 "b7902f3cab3845d8dee4fa784cc0a1e36e35aa7016024024b089108b94ab0fa1"
    else
      url "https://github.com/spinip/spinip/releases/download/v0.3.0/spinip-0.3.0-x86_64-linux-gnu.tar.xz"
      sha256 "6120996d81ce39e814a94dbf5e884dbb0b3e080d4c41e3aabf0107ac43b3786e"
    end
  end

  def install
    # 归档里是 spinip-0.3.0-<target>/spinip；Homebrew 会剥掉 tarball 的顶层目录，
    # 两种布局都认（不剥时是 */spinip，剥了就是 spinip）
    bin.install Dir["spinip", "*/spinip"].first
  end
end
