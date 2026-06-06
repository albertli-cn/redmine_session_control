# frozen_string_literal: true

module RedmineSessionControl
  module UserPatch
    def self.included(base)
      base.class_eval do
        safe_attributes 'allow_multi_session',
                        if: lambda { |_user, current_user|
                          current_user&.admin?
                        }

        after_initialize :session_control_apply_default_allow_multi_session, if: :new_record?
        after_save :session_control_enforce_on_restrict

        attr_accessor :session_control_import_allow_multi_session_invalid

        validate :session_control_validate_import_allow_multi_session, on: :create
      end
    end

    def allow_multi_session?
      allow_multi_session != false
    end

    # Keep one session token and remove autologin tokens when restricted to single device.
    def session_control_enforce_single_session!
      Token.where(user_id: id, action: 'autologin').delete_all

      sessions = Token.where(user_id: id, action: 'session').order(updated_on: :desc)
      stale_ids = sessions.offset(1).ids
      Token.where(id: stale_ids).delete_all if stale_ids.any?
    end

    # Remove all session and autologin tokens; user is logged out on the next request.
    def session_control_kick_offline!
      Token.where(user_id: id, action: %w(session autologin)).delete_all
    end

    # Remove other sessions before issuing a new token for single-device users.
    def generate_session_token
      unless allow_multi_session?
        Token.where(user_id: id, action: %w(session autologin)).delete_all
      end
      super
    end

    def session_control_enforce_on_restrict
      return unless saved_change_to_allow_multi_session?
      return if allow_multi_session?

      session_control_enforce_single_session!
    end

    def session_control_apply_default_allow_multi_session
      return if allow_multi_session_changed?

      settings = Setting.plugin_redmine_session_control || {}
      default = settings['default_allow_multi_session']
      self.allow_multi_session = default != '0' && default != false
    end

    def session_control_validate_import_allow_multi_session
      value = session_control_import_allow_multi_session_invalid
      return if value.blank?

      errors.add(
        :base,
        I18n.t(:error_session_control_allow_multi_session_invalid_value,
               :value => value,
               :yes => I18n.t(:general_text_yes),
               :no => I18n.t(:general_text_no))
      )
    end
  end
end
