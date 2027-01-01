class Orcher < Formula
  desc "The ORCHER command-line interface: run an engine, start and inspect workflows, on your machine or a self-hosted server"
  homepage "https://github.com/orcher-io"
  version "0.2.4"
  if OS.mac?
    if Hardware::CPU.arm?
      url "https://github.com/orcher-io/cli/releases/download/v0.2.4/orcher-aarch64-apple-darwin.tar.xz"
      sha256 "4e2492c96b638da404befc5277c8d840b99dfb08c6d2d71a806f06ff3730b493"
    end
    if Hardware::CPU.intel?
      url "https://github.com/orcher-io/cli/releases/download/v0.2.4/orcher-x86_64-apple-darwin.tar.xz"
      sha256 "afca49bb3d16f2964eacdf1168e3884f1cf21a9e205f88f143ca9123f72cc718"
    end
  end
  if OS.linux?
    if Hardware::CPU.arm?
      url "https://github.com/orcher-io/cli/releases/download/v0.2.4/orcher-aarch64-unknown-linux-gnu.tar.xz"
      sha256 "9153dc80ac823ddded8812ac0a534075f5ae8c7cc47154a6b10f24085c50f71c"
    end
    if Hardware::CPU.intel?
      url "https://github.com/orcher-io/cli/releases/download/v0.2.4/orcher-x86_64-unknown-linux-gnu.tar.xz"
      sha256 "9b1478b38e32bf8dfc829efd8fcb33a73dde6e2c68fa3fa4127756c6e9e9be12"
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
