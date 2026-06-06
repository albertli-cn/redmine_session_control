# frozen_string_literal: true

module RedmineSessionControl
  module UserClassPatch
    def verify_session_token(user_id, token)
      return false if user_id.blank? || token.blank?

      user = User.find_by(id: user_id)
      if user&.respond_to?(:allow_multi_session?) && !user.allow_multi_session?
        session_control_verify_single_session_token(user_id, token)
      else
        super
      end
    end

    def session_control_verify_single_session_token(user_id, token)
      token_scope = Token.where(:user_id => user_id, :value => token.to_s, :action => 'session')
      if Setting.session_lifetime?
        token_scope = token_scope.where('created_on > ?', Setting.session_lifetime.to_i.minutes.ago)
      end
      if Setting.session_timeout?
        token_scope = token_scope.where('updated_on > ?', Setting.session_timeout.to_i.minutes.ago)
      end
      token_row = token_scope.first
      return false unless token_row

      all_scope = Token.where(:user_id => user_id, :action => 'session')
      if Setting.session_lifetime?
        all_scope = all_scope.where('created_on > ?', Setting.session_lifetime.to_i.minutes.ago)
      end
      if Setting.session_timeout?
        all_scope = all_scope.where('updated_on > ?', Setting.session_timeout.to_i.minutes.ago)
      end

      latest = all_scope.order(:updated_on => :desc, :id => :desc).first
      return false unless latest
      return false unless ActiveSupport::SecurityUtils.secure_compare(latest.value.to_s, token.to_s)

      stale_ids = all_scope.where.not(:id => latest.id).ids
      Token.where(:id => stale_ids).delete_all if stale_ids.any?

      if token_row.updated_on <= 1.minute.ago
        token_row.update_column(:updated_on, Time.current)
      end
      true
    end
  end
end
