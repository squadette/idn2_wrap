# frozen_string_literal: true

require "idn2_wrap"

RSpec.describe Idn2Wrap do
  describe ".to_ascii / .to_unicode" do
    it "round-trips a simple Unicode domain" do
      unicode = "bücher.de"
      ascii   = Idn2Wrap.to_ascii(unicode)
      expect(ascii).to eq("xn--bcher-kva.de")

      back = Idn2Wrap.to_unicode(ascii)
      expect(back).to eq(unicode)
    end

    it "round-trips a Cyrillic domain" do
      unicode = "книги.бг"
      ascii   = Idn2Wrap.to_ascii(unicode)
      expect(ascii).to eq("xn--c1ajbfp.xn--90ae")

      back = Idn2Wrap.to_unicode(ascii)
      expect(back).to eq(unicode)
    end

    it "round-trips a Devanagari domain" do
      unicode = "कंपनी.भारत"
      ascii   = Idn2Wrap.to_ascii(unicode)
      expect(ascii).to eq("xn--i1b1b4ch5i.xn--h2brj9c")

      back = Idn2Wrap.to_unicode(ascii)
      expect(back).to eq(unicode)
    end

    it "round-trips a Thai domain" do
      unicode = "บางกอกสตรีทวิว.ไทย"
      ascii   = Idn2Wrap.to_ascii(unicode)
      expect(ascii).to eq("xn--12caq2dkn1e7aaz5a1d9al.xn--o3cw4h")

      back = Idn2Wrap.to_unicode(ascii)
      expect(back).to eq(unicode)
    end

    it "raises a helpful error on NUL characters" do
      bad = "bad\u0000label.example"
      expect {
        Idn2Wrap.to_ascii(bad)
      }.to raise_error(ArgumentError) { |e|
        expect(e.message).to match(/string contains null byte/i)
      }
    end

    it "raises a helpful error on invalid input" do
      # Inject a Unicode Replacement Character into the label which should fail
      bad = "bad\uFFFDlabel.example"
      expect {
        Idn2Wrap.to_ascii(bad)
      }.to raise_error(Idn2Wrap::Error) { |e|
        expect(e.code).to be_a(Integer)
        expect(e.message).to match(/libidn2/i)
      }
    end

    it "handles incorrect Punycode syntax" do
      bad = "xn--1.xn--o3cw4h"
      expect {
        Idn2Wrap.to_ascii(bad)
      }.to raise_error(Idn2Wrap::Error) { |e|
        expect(e.code).to be_a(Integer)
        expect(e.message).to match(/libidn2/i)
      }
    end
  end

  describe ".check_version" do
    it "returns a non-empty UTF-8 version string when no minimum is required" do
      v = Idn2Wrap.check_version
      expect(v).to be_a(String)
      expect(v).not_to be_empty
      expect(v.encoding).to eq(Encoding::UTF_8)
      # Typical libidn2 versions look like "2.3.4" (optionally with suffixes)
      expect(v).to match(/\A\d+\.\d+(\.\d+)?([\-+].+)?\z/)
    end

    it "returns nil when the requested minimum version is absurdly high" do
      expect(Idn2Wrap.check_version("999.0.0")).to be_nil
    end

    it "accepts a realistic minimum and returns the actual version if satisfied" do
      # Pick a very old baseline so modern installs pass.
      v = Idn2Wrap.check_version("1.0.0")
      expect(v).to be_a(String)
      expect(v).not_to be_empty
    end
  end
end
