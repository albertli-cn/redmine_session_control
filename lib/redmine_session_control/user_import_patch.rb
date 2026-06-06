# frozen_string_literal: true

require_relative 'boolean_import_value'

module RedmineSessionControl
  module UserImportPatch
    def build_object(row, item)
      object = super
      return object unless object

      return object unless mapping['allow_multi_session'].present?

      value = row_value(row, 'allow_multi_session')
      return object if value.blank?

      yes_label = lu(user, :general_text_yes)
      no_label = lu(user, :general_text_no)

      unless BooleanImportValue.valid?(value, :yes_label => yes_label, :no_label => no_label)
        object.session_control_import_allow_multi_session_invalid = BooleanImportValue.normalize(value)
        return object
      end

      object.allow_multi_session = BooleanImportValue.true?(value, :yes_label => yes_label)
      object
    end
  end
end

UserImport.prepend RedmineSessionControl::UserImportPatch unless UserImport.ancestors.include?(RedmineSessionControl::UserImportPatch)

unless UserImport::AUTO_MAPPABLE_FIELDS.key?('allow_multi_session')
  UserImport::AUTO_MAPPABLE_FIELDS['allow_multi_session'] = 'field_allow_multi_session'
end
