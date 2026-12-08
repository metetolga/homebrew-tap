# SPDX-License-Identifier: GPL-3.0-or-later
class SteamShelfmark < Formula
  desc "Rename games and set their sort order in your local Steam library"
  homepage "https://github.com/metetolga/steam-shelfmark"
  url "https://github.com/metetolga/steam-shelfmark/archive/refs/tags/v0.6.3.tar.gz"
  sha256 "d8764354985fd717394705623d2ddb87443ccede51c87fb53ae14709b5b64584"
  license "GPL-3.0-or-later"
  head "https://github.com/metetolga/steam-shelfmark.git", branch: "main"

  depends_on "cmake" => :build
  depends_on "nlohmann-json" => :build
  depends_on :macos

  def install
    system "cmake", "-S", ".", "-B", "build", "-DBUILD_TESTING=OFF", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/steam-shelfmark --version")

    # A tiny generated appinfo.vdf (v29) with apps 70 "Half-Life" and 220 "Half-Life 2".
    vdf = testpath/"appinfo.vdf"
    vdf.binwrite [<<~HEX.delete("\n")].pack("H*")
      2944560701000000fa00000000000000460000006a0000000200000000f1536500000000
      0000000019be811962dd26fc8c77d36f34205f89cb9b167640e20100f831c45f74d6cc13
      3432ed56178494250540f04d00000000000001000000010200000048616c662d4c696665
      00020300000092100000030400000000009040080808dc0000006c0000000200000000f1
      53650000000000000000d8a023724f2ed978ae3b62f28dd69a5dc9e19ccf40e20100e8a0
      48e86ab422ce3dc8e8d9931492614e5b7cda00000000000001000000010200000048616c
      662d4c696665203200020300000092100000030400000000009040080808000000000500
      0000617070696e666f00636f6d6d6f6e006e616d650067616d65696400726174696e6700
    HEX
    files = ["-f", vdf.to_s, "--overrides", (testpath/"overrides.json").to_s]

    assert_match "220\tHalf-Life 2", shell_output("#{bin}/steam-shelfmark list half #{files.join(" ")}")
    system bin/"steam-shelfmark", "set-name", "220", "HL2 (renamed)", *files
    assert_equal "HL2 (renamed)", shell_output("#{bin}/steam-shelfmark name 220 #{files.join(" ")}").chomp
    assert_match "active", shell_output("#{bin}/steam-shelfmark list-overrides #{files.join(" ")}")
    system bin/"steam-shelfmark", "remove", "220", *files
    assert_equal "Half-Life 2", shell_output("#{bin}/steam-shelfmark name 220 #{files.join(" ")}").chomp

    # Wrong usage exits 2.
    shell_output("#{bin}/steam-shelfmark set-name 220", 2)
  end
end
