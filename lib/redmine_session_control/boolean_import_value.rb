# frozen_string_literal: true

module RedmineSessionControl
  module BooleanImportValue
    module_function

    def normalize(value)
      value.to_s.strip
    end

    def valid?(value, yes_label:, no_label:)
      normalized = normalize(value)
      normalized == yes_label || normalized == '1' ||
        normalized == no_label || normalized == '0'
    end

    def true?(value, yes_label:)
      normalized = normalize(value)
      normalized == yes_label || normalized == '1'
    end
  end
end
