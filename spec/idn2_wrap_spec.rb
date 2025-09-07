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

    it "supports NONTRANSITIONAL vs TRANSITIONAL ß behavior" do
      # With TRANSITIONAL, 'ß' becomes 'ss' (IDNA2003-like mapping)
      transitional_ascii = Idn2Wrap.to_ascii(
        "straße.de",
        flags: Idn2Wrap::Flags::TRANSITIONAL
      )
      expect(transitional_ascii).to eq("strasse.de")

      # With NONTRANSITIONAL, we preserve ß via punycode
      nontransitional_ascii = Idn2Wrap.to_ascii(
        "straße.de",
        flags: Idn2Wrap::Flags::NONTRANSITIONAL
      )
      expect(nontransitional_ascii).to eq("xn--strae-oqa.de")

      # And we can decode back
      decoded = Idn2Wrap.to_unicode(nontransitional_ascii)
      expect(decoded).to eq("straße.de")
    end

    it "raises a helpful error on invalid input" do
      # Inject a NUL into the label which should fail
      bad = "bad\uFFFDlabel.example"
      expect {
        Idn2Wrap.to_ascii(bad)
      }.to raise_error(Idn2Wrap::Error) { |e|
        expect(e.code).to be_a(Integer)
        expect(e.message).to match(/libidn2/i)
      }
    end
  end
end
