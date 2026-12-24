# typed: false
class Spinip < Formula
  desc "Speed-pin the fastest edge IPs to your /etc/hosts — a zero-daemon Zig CLI."
  homepage "https://github.com/spinip/spinip"
  version "0.4.1"
  license "MIT"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/spinip/spinip/releases/download/v0.3.0/spinip-0.4.1-aarch64-macos.tar.xz"
      sha256 "38544a37b6c97b3044453b388685a7eba66f3558e7a2538164a685e849f998c7"
    else
      url "https://github.com/spinip/spinip/releases/download/v0.3.0/spinip-0.4.1-x86_64-macos.tar.xz"
      sha256 "8b00812cd560de9fae71d67ce59d8d21e4c0628b414efd7709ec337bb34dad58"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/spinip/spinip/releases/download/v0.3.0/spinip-0.4.1-aarch64-linux-gnu.tar.xz"
      sha256 "35b13e1e742c693baf9cd45a37ba82c3e88460c812b200de40fd022c14c1fcab"
    else
      url "https://github.com/spinip/spinip/releases/download/v0.3.0/spinip-0.4.1-x86_64-linux-gnu.tar.xz"
      sha256 "8ddc7ea8ab623eaabfffabd44afd702fd8a600177fccbc17d97610c85a6742a6"
    end
  end

  def install
    # 归档里是 spinip-0.3.0-<target>/spinip；Homebrew 会剥掉 tarball 的顶层目录，
    # 两种布局都认（不剥时是 */spinip，剥了就是 spinip）
    bin.install Dir["spinip", "*/spinip"].first
  end
end
