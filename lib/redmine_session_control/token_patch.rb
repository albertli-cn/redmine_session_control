# frozen_string_literal: true

module RedmineSessionControl
  module TokenPatch
    MULTI_SESSION_MAX = 10
    SINGLE_SESSION_MAX = 1
    CONTROLLED_ACTIONS = %w(session autologin).freeze

    def max_instances
      limit = super
      session_user = session_control_user
      return limit unless session_user
      return limit unless CONTROLLED_ACTIONS.include?(action.to_s)
      return limit unless session_user.respond_to?(:allow_multi_session?)

      session_user.allow_multi_session? ? MULTI_SESSION_MAX : SINGLE_SESSION_MAX
    end

    def delete_previous_tokens
      uid = user_id.presence || user&.id
      if uid
        session_user = user || User.find_by(id: uid)
        if session_user&.respond_to?(:allow_multi_session?) && !session_user.allow_multi_session? &&
           CONTROLLED_ACTIONS.include?(action.to_s)
          Token.where(:user_id => uid, :action => action).delete_all
          return
        end
      end

      super
    end

    private

    def session_control_user
      user || User.find_by(id: user_id)
    end
  end
end
