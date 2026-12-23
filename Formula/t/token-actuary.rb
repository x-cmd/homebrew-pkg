# typed: false
class TokenActuary < Formula
  desc "Audit LLM API tokens and usage — reports what each token costs and where it is spent."
  homepage "https://github.com/ljh-sh/token-actuary"
  version "0.1.2"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/ljh-sh/token-actuary/releases/download/v0.1.2/token-actuary-darwin-arm64.tar.xz"
      sha256 "9ef7ed5afdd36e03a36c30dd55b31ad55df3306be6632318e170fb74d19834b1"
    else
      url "https://github.com/ljh-sh/token-actuary/releases/download/v0.1.2/token-actuary-darwin-x64.tar.xz"
      sha256 "02761a13cf4e6ec8a519bb5608d08edabbe070ebdac39c14e6d8b59e829daa1c"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/ljh-sh/token-actuary/releases/download/v0.1.2/token-actuary-linux-arm64.tar.xz"
      sha256 "98440f5c271b7ad380bdda9f38738bfe26349eb483505ebe13bf58ff9d84be34"
    else
      url "https://github.com/ljh-sh/token-actuary/releases/download/v0.1.2/token-actuary-linux-x64.tar.xz"
      sha256 "de654bc85fff5ce02efa3217da9a1c70983b2286c128e4c41d8d33fd414b9d3c"
    end
  end

  def install
    # 归档里是单文件 token-actuary-<plat>（macOS 包里还有 ._ 资源叉，不匹配这个 glob）
    bin.install Dir["token-actuary-*"].first => "token-actuary"
  end
end
