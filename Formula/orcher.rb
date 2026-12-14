class Orcher < Formula
  desc "The ORCHER command-line interface: run an engine, start and inspect workflows, on your machine or a self-hosted server"
  homepage "https://github.com/orcher-io"
  version "0.1.7"
  if OS.mac?
    if Hardware::CPU.arm?
      url "https://github.com/orcher-io/cli/releases/download/v0.1.7/orcher-aarch64-apple-darwin.tar.xz"
      sha256 "4489738524f8a74671c063735afa18a7ca4009d9d374940b875f041248a205d4"
    end
    if Hardware::CPU.intel?
      url "https://github.com/orcher-io/cli/releases/download/v0.1.7/orcher-x86_64-apple-darwin.tar.xz"
      sha256 "fc745c50bb9958ffb8630cec176a9670eb4fbf9a9ec072d06a39bf70a5691bd1"
    end
  end
  if OS.linux?
    if Hardware::CPU.arm?
      url "https://github.com/orcher-io/cli/releases/download/v0.1.7/orcher-aarch64-unknown-linux-gnu.tar.xz"
      sha256 "09cc9a893cd29292d49e3dc7fe729c1f8ed0c93361b5532855c10710e8ae814b"
    end
    if Hardware::CPU.intel?
      url "https://github.com/orcher-io/cli/releases/download/v0.1.7/orcher-x86_64-unknown-linux-gnu.tar.xz"
      sha256 "2c4e7c334596cf11a602ba5d1711150763c204a2852a353dfb28112afb8cd93c"
    end
  end
  license "Apache-2.0"

  BINARY_ALIASES = {
    "aarch64-apple-darwin": {},
    "aarch64-unknown-linux-gnu": {},
    "aarch64-unknown-linux-musl-dynamic": {},
    "aarch64-unknown-linux-musl-static": {},
    "x86_64-apple-darwin": {},
    "x86_64-pc-windows-gnu": {},
    "x86_64-unknown-linux-gnu": {},
    "x86_64-unknown-linux-musl-dynamic": {},
    "x86_64-unknown-linux-musl-static": {}
  }

  def target_triple
    cpu = Hardware::CPU.arm? ? "aarch64" : "x86_64"
    os = OS.mac? ? "apple-darwin" : "unknown-linux-gnu"

    "#{cpu}-#{os}"
  end

  def install_binary_aliases!
    BINARY_ALIASES[target_triple.to_sym].each do |source, dests|
      dests.each do |dest|
        bin.install_symlink bin/source.to_s => dest
      end
    end
  end

  def install
    if OS.mac? && Hardware::CPU.arm?
      bin.install "orcher"
    end
    if OS.mac? && Hardware::CPU.intel?
      bin.install "orcher"
    end
    if OS.linux? && Hardware::CPU.arm?
      bin.install "orcher"
    end
    if OS.linux? && Hardware::CPU.intel?
      bin.install "orcher"
    end

    install_binary_aliases!

    # Homebrew will automatically install these, so we don't need to do that
    doc_files = Dir["README.*", "readme.*", "LICENSE", "LICENSE.*", "CHANGELOG.*"]
    leftover_contents = Dir["*"] - doc_files

    # Install any leftover files in pkgshare; these are probably config or
    # sample files.
    pkgshare.install(*leftover_contents) unless leftover_contents.empty?
  end
end
