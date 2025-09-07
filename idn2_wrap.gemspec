# frozen_string_literal: true

Gem::Specification.new do |spec|
  spec.name          = "idn2_wrap"
  spec.version       = File.read(File.expand_path("lib/idn2_wrap/version.rb", __dir__)).match(/VERSION\s*=\s*["'](.+)["']/)[1]
  spec.authors       = ["Alexey Makhotkin / ChatGPT"]
  spec.email         = ["squadette@gmail.com"]

  spec.summary       = "Minimal FFI wrapper for libidn2: to_ascii / to_unicode"
  spec.description   = "A tiny Ruby FFI wrapper exposing libidn2's to_ascii and to_unicode functions."
  spec.homepage      = "https://github.com/squadette/idn2_wrap"
  spec.license       = "MIT"

  spec.files         = Dir["lib/**/*", "README.md", "Rakefile", "Gemfile", "idn2_wrap.gemspec"]
  spec.require_paths = ["lib"]

  spec.add_dependency "ffi", ">= 1.15", "< 2.0"

  spec.add_development_dependency "rspec", "~> 3.12"

  spec.metadata = {
    "source_code_uri" => spec.homepage
  }
end
