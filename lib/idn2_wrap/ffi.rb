# frozen_string_literal: true

require "ffi"

module Idn2Wrap
  module LibC
    extend FFI::Library
    ffi_lib FFI::Library::LIBC
    attach_function :free, [:pointer], :void
  end

  module IDN2
    extend FFI::Library
    # On most systems this will resolve correctly as "idn2".
    # If needed, set ENV["IDN2_LIB"] to an explicit path or library name.
    ffi_lib(ENV["IDN2_LIB"] || "idn2")

    # int idn2_to_ascii_8z(const char *input, char **output, int flags);
    attach_function :idn2_to_ascii_8z, [:string, :pointer, :int], :int

    # int idn2_to_unicode_8z8z(const char *input, char **output, int flags);
    attach_function :idn2_to_unicode_8z8z, [:string, :pointer, :int], :int

    # const char *idn2_strerror(int rc);
    attach_function :idn2_strerror, [:int], :string

    # const char *idn2_check_version(const char *req_version);
    attach_function :idn2_check_version, [:string], :string
  end

  # Raised on non-zero libidn2 return codes.
  class Error < StandardError
    attr_reader :code
    def initialize(code, message)
      @code = code
      super("[libidn2 #{code}] #{message}")
    end
  end

  # Common flags people often want (values are stable in libidn2,
  # but we keep them optional to avoid drift; pass integers if you prefer).
  # If you know specific flags you want, pass them via `flags:`.
  module Flags
    # These values match libidn2 headers as of typical distributions.
    # They are provided for convenience; you can omit and keep flags=0.
    NFC_INPUT         = 0x0001  # IDN2_NFC_INPUT
    ALLOW_UNASSIGNED  = 0x0002  # IDN2_ALLOW_UNASSIGNED
    USE_STD3_ASCII    = 0x0004  # IDN2_USE_STD3_ASCII_RULES
    TRANSITIONAL      = 0x0008  # IDN2_TRANSITIONAL
    NONTRANSITIONAL   = 0x0010  # IDN2_NONTRANSITIONAL
  end

  module_function

  # Convert a Unicode domain (e.g., "münich.example") to ASCII/Punycode ("xn--mnich-kva.example").
  #
  # @param input [String] Unicode domain or label
  # @param flags [Integer] Optional libidn2 flags (default 0)
  # @return [String] ASCII/Punycode domain
  # @raise [Idn2Wrap::Error] on libidn2 failure
  def to_ascii(input, flags: 0)
    out_pp = FFI::MemoryPointer.new(:pointer)
    rc = IDN2.idn2_to_ascii_8z(input, out_pp, flags)
    raise Error.new(rc, IDN2.idn2_strerror(rc)) unless rc == 0

    out_p = out_pp.read_pointer
    begin
      out_p.read_string
    ensure
      LibC.free(out_p)
    end
  end

  # Convert an ASCII/Punycode domain (e.g., "xn--mnich-kva.example") to Unicode ("münich.example").
  #
  # @param input [String] ASCII/Punycode domain or label
  # @param flags [Integer] Optional libidn2 flags (default 0)
  # @return [String] Unicode domain
  # @raise [Idn2Wrap::Error] on libidn2 failure
  def to_unicode(input, flags: 0)
    out_pp = FFI::MemoryPointer.new(:pointer)
    rc = IDN2.idn2_to_unicode_8z8z(input, out_pp, flags)
    raise Error.new(rc, IDN2.idn2_strerror(rc)) unless rc == 0

    out_p = out_pp.read_pointer
    begin
      out_p.read_string.force_encoding("UTF-8").encode("UTF-8", invalid: :replace, undef: :replace)
    ensure
      LibC.free(out_p)
    end
  end

  # Return the libidn2 version string, or nil if the runtime version is
  # older than the given minimum.
  #
  # @param req_version [String, nil] Minimum version required (e.g., "2.3.0"), or nil
  # @return [String, nil] Actual version string, or nil if requirement not met
  def check_version(req_version = nil)
    v = IDN2.idn2_check_version(req_version)
    v.nil? ? nil : v.dup.force_encoding("UTF-8")
  end
end
