#!/usr/bin/env python3
"""渲染器 —— 把 pkg 描述 + release 清单变成各生态仓库的配方。

输入：
  pkg.yml    包级描述（name / desc / license / homepage / bin / install）
  meta.yml   release 自带清单（版本 → tree → sha256 / size / layout）

输出：
  Homebrew   <out>/Formula/<首字母>/<name>.rb
  Scoop      <out>/bucket/<name>.json

用法：
  render.py --pkg-yml pkg.yml --manifest meta.yml \
            --repo x-cmd-pkgbuild/resvg \
            --out-homebrew ~/.x-repo/github.com/x-cmd/homebrew-pkg \
            --out-scoop    ~/.x-repo/github.com/x-cmd/scoop-pkg
"""

import argparse
import json
import os
import sys

try:
    import yaml
except ImportError:
    sys.exit("需要 PyYAML：pip3 install pyyaml")

# x-cmd tree 约定 → 各生态平台
TREE_TO_BREW = {
    "darwin.arm64": ("macos", "arm64"),
    "darwin.x64": ("macos", "x86_64"),
    "linux.arm64": ("linux", "aarch64"),
    "linux.x64": ("linux", "x86_64"),
    "win.x64": ("windows", "x86_64"),
}


def load(path):
    with open(path, encoding="utf-8") as f:
        return yaml.safe_load(f) or {}


def desc_of(pkg_yml, lang="en"):
    d = pkg_yml.get("desc") or ""
    if isinstance(d, dict):
        return d.get(lang) or d.get("cn") or next(iter(d.values()), "")
    return d


def class_name(name):
    parts = [p for p in name.replace("-", "_").split("_") if p]
    return "".join(p[0].upper() + p[1:] for p in parts)


def bottle_block(bottles, root_url):
    """bottles: {平台标签: sha256}；渲染成 Homebrew 的 bottle 段。"""
    if not bottles:
        return []
    lines = ["  bottle do"]
    for tag in sorted(bottles):
        lines.append(f'    sha256 cellar: :any, {tag}: "{bottles[tag]}"')
    lines.append(f'    root_url "{root_url}"')
    lines.append("  end")
    lines.append("")
    return lines


def render_brew(pkg_yml, manifest, repo, bottles=None, root_url=None):
    name = pkg_yml["name"]
    version = manifest["version"].lstrip("v")
    assets = manifest["assets"]
    base = f"https://github.com/{repo}/releases/download/{manifest['version']}"

    def pick(os_, arch):
        # tree 形如 linux.x64.0：只比 os 与 arch 两段，后缀是构建变体
        for tree, info in assets.items():
            parts = tree.split(".")
            if len(parts) >= 2 and parts[0] == os_ and parts[1] == arch:
                return info
        return None

    lines = []
    lines.append("# typed: false")
    lines.append(f"class {class_name(name)} < Formula")
    lines.append(f'  desc "{desc_of(pkg_yml)}"')
    lines.append(f'  homepage "{pkg_yml.get("homepage", "")}"')
    lines.append(f'  version "{version}"')
    lic = pkg_yml.get("license")
    if lic:
        lines.append(f'  license "{lic}"')
    lines.append("")

    for brew_os, blocks in (("darwin", "on_macos"), ("linux", "on_linux")):
        lines.append(f"  {blocks} do")
        first = True
        for arch, cond in (("arm64", "Hardware::CPU.arm?"), ("x64", "Hardware::CPU.is_64_bit?")):
            info = pick(brew_os, arch)
            if not info:
                continue
            if first:
                lines.append(f"    if {cond}")
            else:
                lines.append("    else")
            lines.append(f'      url "{base}/{info["file"]}"')
            lines.append(f'      sha256 "{info["sha256"]}"')
            first = False
        lines.append("    end")
        lines.append("  end")
        lines.append("")

    if root_url:
        lines.extend(bottle_block(bottles or {}, root_url))
    lines.append("  def install")
    # Homebrew 解包后 cwd 已在 tree 目录里，所以路径不带顶层目录
    lines.append('    bin.install Dir["bin/*"]')
    lines.append('    include.install Dir["include/*"]')
    lines.append('    lib.install Dir["lib/*"]')
    for role, dest in sorted((pkg_yml.get("install") or {}).items()):
        # Homebrew 的 install 不会自建多级目标目录，先 mkpath
        lines.append(f'    Dir["{role}/*"].each do |f|')
        lines.append(f'      d = prefix/"{dest}"')
        lines.append("      d.mkpath")
        lines.append("      d.install f")
        lines.append("    end")
    lines.append("  end")
    lines.append("end")
    return "\n".join(lines) + "\n"


def render_scoop(pkg_yml, manifest, repo):
    name = pkg_yml["name"]
    assets = manifest["assets"]
    base = f"https://github.com/{repo}/releases/download/{manifest['version']}"
    info = next((i for t, i in assets.items() if t.split(".")[:2] == ["win", "x64"]), None)
    if not info:
        return None

    bins = (info.get("layout") or {}).get("bin") or pkg_yml.get("bin") or []
    manifest_out = {
        "version": manifest["version"].lstrip("v"),
        "description": desc_of(pkg_yml),
        "homepage": pkg_yml.get("homepage", ""),
        "license": pkg_yml.get("license", ""),
        "architecture": {
            "x64": {
                "url": f'{base}/{info["file"]}',
                "hash": f'sha256:{info["sha256"]}',
            }
        },
        "url": f'{base}/{info["file"]}',
        "hash": f'sha256:{info["sha256"]}',
    }
    if len(bins) == 1:
        manifest_out["bin"] = bins[0]
    elif bins:
        manifest_out["bin"] = [[b, b.replace(".exe", "")] for b in bins]
    return json.dumps(manifest_out, indent=2, ensure_ascii=False) + "\n"


def write(path, content):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(content)
    print(f"写到 {path}")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--pkg-yml", required=True)
    ap.add_argument("--manifest", required=True)
    ap.add_argument("--repo", required=True, help="owner/repo（release 所在）")
    ap.add_argument("--out-homebrew")
    ap.add_argument("--out-scoop")
    ap.add_argument("--out-nix")
    ap.add_argument("--bottles", help="bottle 哈希表（JSON：{平台标签: sha256}）")
    ap.add_argument("--bottle-root-url", help="bottle 的 root_url（release 下载前缀）")
    args = ap.parse_args()

    pkg_yml = load(args.pkg_yml)
    manifest = load(args.manifest)
    name = pkg_yml["name"]

    if args.out_homebrew:
        p = os.path.join(args.out_homebrew, "Formula", name[0], f"{name}.rb")
        bottles = json.loads(args.bottles) if args.bottles else None
        write(p, render_brew(pkg_yml, manifest, args.repo, bottles, args.bottle_root_url))

    if args.out_scoop:
        content = render_scoop(pkg_yml, manifest, args.repo)
        if content:
            write(os.path.join(args.out_scoop, "bucket", f"{name}.json"), content)
        else:
            print(f"跳过 scoop：{name} 没有 win.x64 产物")


if __name__ == "__main__":
    main()
