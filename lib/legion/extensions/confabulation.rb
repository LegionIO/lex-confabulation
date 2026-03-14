# frozen_string_literal: true

require 'legion/extensions/confabulation/version'
require 'legion/extensions/confabulation/helpers/constants'
require 'legion/extensions/confabulation/helpers/claim'
require 'legion/extensions/confabulation/helpers/confabulation_engine'
require 'legion/extensions/confabulation/runners/confabulation'

module Legion
  module Extensions
    module Confabulation
      extend Legion::Extensions::Core if Legion::Extensions.const_defined? :Core
    end
  end
end
