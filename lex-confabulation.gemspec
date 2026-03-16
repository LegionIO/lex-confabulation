# frozen_string_literal: true

require_relative 'lib/legion/extensions/confabulation/version'

Gem::Specification.new do |spec|
  spec.name          = 'lex-confabulation'
  spec.version       = Legion::Extensions::Confabulation::VERSION
  spec.authors       = ['Esity']
  spec.email         = ['matthewdiverson@gmail.com']

  spec.summary       = 'LEX Confabulation'
  spec.description   = 'Confabulation detection and confidence calibration for brain-modeled agentic AI'
  spec.homepage      = 'https://github.com/LegionIO/lex-confabulation'
  spec.license       = 'MIT'
  spec.required_ruby_version = '>= 3.4'

  spec.metadata['homepage_uri']        = spec.homepage
  spec.metadata['source_code_uri']     = 'https://github.com/LegionIO/lex-confabulation'
  spec.metadata['documentation_uri']   = 'https://github.com/LegionIO/lex-confabulation'
  spec.metadata['changelog_uri']       = 'https://github.com/LegionIO/lex-confabulation'
  spec.metadata['bug_tracker_uri']     = 'https://github.com/LegionIO/lex-confabulation/issues'
  spec.metadata['rubygems_mfa_required'] = 'true'

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    Dir.glob('{lib,spec}/**/*') + %w[lex-confabulation.gemspec Gemfile LICENSE README.md]
  end
  spec.require_paths = ['lib']
  spec.add_development_dependency 'legion-gaia'
end
