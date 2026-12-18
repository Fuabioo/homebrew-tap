# Written by `xtask release` in Fuabioo/skills; edit it there.
class FuabiooSkills < Formula
  desc "Fuabioo's engineering skills for Claude Code, as an encrypted payload"
  homepage "https://github.com/Fuabioo/homebrew-tap"
  version "0.2.0"

  on_macos do
    on_arm do
      url "https://github.com/Fuabioo/homebrew-tap/releases/download/fuabioo-skills-v0.2.0/fuabioo-skills-darwin-arm64"
      sha256 "5705f491fb0508c631cc0542adc6b63ff9ca49a5d86efbad8e5aa79738c0e322"

      resource "payload" do
        url "https://github.com/Fuabioo/homebrew-tap/releases/download/fuabioo-skills-v0.2.0/payload-darwin-arm64.fsk"
        sha256 "ae04738706df742a44f1592ca743498e5f52c6d4e0a21f3402e8f4d6fec42756"
      end
    end

    # The token-leak guard blocks every tool call while gitleaks is missing.
    depends_on "gitleaks"
  end

  on_linux do
    on_intel do
      url "https://github.com/Fuabioo/homebrew-tap/releases/download/fuabioo-skills-v0.2.0/fuabioo-skills-linux-x86_64"
      sha256 "0813803abde030d9263e720408b9397996332adfb5f108585719f3fa381df983"

      resource "payload" do
        url "https://github.com/Fuabioo/homebrew-tap/releases/download/fuabioo-skills-v0.2.0/payload-linux-x86_64.fsk"
        sha256 "b458534368eec3c356835905eb07fc5291e0aa56b5e9cb5d354b192ce43d8a84"
      end
    end
  end

  def install
    binary = Dir["fuabioo-skills-*"].first
    odie "the fuabioo-skills binary is missing from the download" if binary.nil?
    chmod 0755, binary
    bin.install binary => "fuabioo-skills"
    resource("payload").stage do
      payload = Dir["*.fsk"].first
      odie "the payload is missing from the download" if payload.nil?
      pkgshare.install payload => "payload.fsk"
    end
  end

  def caveats
    <<~EOS
      The skills are encrypted. With FUABIOO_SKILLS_PASSPHRASE set, run:
        fuabioo-skills setup --claude
      Run it again after every `brew upgrade fuabioo-skills`;
      `fuabioo-skills doctor install` reports a version gap.
      html-doc needs glyphon: brew install fuabioo/private-tap/glyphon
    EOS
  end

  test do
    assert_equal "fuabioo-skills #{version}\n", shell_output("#{bin}/fuabioo-skills version")
  end
end
