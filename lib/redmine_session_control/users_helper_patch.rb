# frozen_string_literal: true

module RedmineSessionControl
  module UsersHelperPatch
    def csv_content(column_name, user)
      case column_name
      when 'allow_multi_session'
        user.allow_multi_session? ? l(:general_text_yes) : l(:general_text_no)
      else
        super
      end
    end

    # Extends UsersHelper#users_to_csv — keep in sync with Redmine core when upgrading.
    def users_to_csv(users)
      Redmine::Export::CSV.generate(:encoding => params[:encoding]) do |csv|
        columns = [
          'login',
          'firstname',
          'lastname',
          'mail',
          'admin',
          'allow_multi_session',
          'status',
          'twofa_scheme',
          'created_on',
          'updated_on',
          'last_login_on',
          'passwd_changed_on'
        ]
        user_custom_fields = UserCustomField.sorted

        csv << columns.map {|column| l('field_' + column)} + user_custom_fields.pluck(:name)
        users = users.preload(:custom_values)
        users.each do |user|
          values = columns.map {|c| csv_content(c, user)} +
                   user_custom_fields.map {|custom_field| user.custom_value_for(custom_field)}

          csv << values.map do |value|
            format_object(value, false) do |v|
              case v.class.name
              when 'Float'
                sprintf('%.2f', v).gsub('.', l(:general_csv_decimal_separator))
              else
                v
              end
            end
          end
        end
      end
    end
  end
end
