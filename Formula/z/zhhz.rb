# typed: false
class Zhhz < Formula
  desc "Self-contained Simplified/Traditional Chinese converter — a pure-Rust OpenCC reimplementation."
  homepage "https://github.com/ljh-sh/zhhz"
  version "0.8.4"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/ljh-sh/zhhz/releases/download/v0.8.4/zhhz-aarch64-apple-darwin.tar.xz"
      sha256 "b27740bca6be75edfe5112ff3d1bf2de917d9e6c9c3bb66f005f96bc8ff622a5"
    else
      url "https://github.com/ljh-sh/zhhz/releases/download/v0.8.4/zhhz-x86_64-apple-darwin.tar.xz"
      sha256 "8b41510fe6d49b8cc359481642401a08e2e70b4a2b16858fb77e163cd58cecdc"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/ljh-sh/zhhz/releases/download/v0.8.4/zhhz-aarch64-unknown-linux-musl.tar.xz"
      sha256 "ab7902f523bfeb2f01c045b3f6d155ac38f7b6f8bcd87724c3efb14052b7b700"
    else
      url "https://github.com/ljh-sh/zhhz/releases/download/v0.8.4/zhhz-x86_64-unknown-linux-musl.tar.xz"
      sha256 "f935739b5c3f090595db0886ce15ea54ad0a6434b5b2a8e935bd55b2dcd7bcfd"
    end
  end

  def install
    # 归档里是 bin/zhhz；Homebrew 会剥掉 tarball 的顶层目录（这里顶层就是 bin/）
    # ⇒ 两种布局都认
    bin.install Dir["zhhz", "bin/zhhz"].first
  end
end