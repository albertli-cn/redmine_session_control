# frozen_string_literal: true

module RedmineSessionControl
  module ImportsControllerPatch
    def self.prepended(base)
      base.prepend_view_path File.expand_path('../../app/views', __dir__)
    end
  end
end
