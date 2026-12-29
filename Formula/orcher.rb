class Orcher < Formula
  desc "The ORCHER command-line interface: run an engine, start and inspect workflows, on your machine or a self-hosted server"
  homepage "https://github.com/orcher-io"
  version "0.2.2"
  if OS.mac?
    if Hardware::CPU.arm?
      url "https://github.com/orcher-io/cli/releases/download/v0.2.2/orcher-aarch64-apple-darwin.tar.xz"
      sha256 "0e80fe0dc18cf16596e6224beee2072e4ace1be3a154c4cfb2879f5275b5f13d"
    end
    if Hardware::CPU.intel?
      url "https://github.com/orcher-io/cli/releases/download/v0.2.2/orcher-x86_64-apple-darwin.tar.xz"
      sha256 "bb86c05130af085dae454a8a710d1822a6f5fdf70d8f827ab2b39588267240c5"
    end
  end
  if OS.linux?
    if Hardware::CPU.arm?
      url "https://github.com/orcher-io/cli/releases/download/v0.2.2/orcher-aarch64-unknown-linux-gnu.tar.xz"
      sha256 "e6313942150504c1c0406b6d400e6da38220a1b1e8cb3c24652e5096957f7f5f"
    end
    if Hardware::CPU.intel?
      url "https://github.com/orcher-io/cli/releases/download/v0.2.2/orcher-x86_64-unknown-linux-gnu.tar.xz"
      sha256 "73033dc163bdddd4dbe729193b0c20d844523e8d7abf0ad5914ca5eaffcba886"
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
