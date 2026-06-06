# frozen_string_literal: true

module RedmineSessionControl
  class Hooks < Redmine::Hook::ViewListener
    render_on :view_users_form, partial: 'redmine_session_control/user_form'
  end
end
