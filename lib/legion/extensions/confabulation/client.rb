# frozen_string_literal: true

require 'legion/extensions/confabulation/helpers/constants'
require 'legion/extensions/confabulation/helpers/claim'
require 'legion/extensions/confabulation/helpers/confabulation_engine'
require 'legion/extensions/confabulation/runners/confabulation'

module Legion
  module Extensions
    module Confabulation
      class Client
        include Runners::Confabulation

        def initialize(**)
          @confabulation_engine = Helpers::ConfabulationEngine.new
        end

        private

        attr_reader :confabulation_engine
      end
    end
  end
end
