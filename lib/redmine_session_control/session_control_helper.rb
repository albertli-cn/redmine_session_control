# frozen_string_literal: true

module RedmineSessionControl
  module SessionControlHelper
    def session_control_toggle_link(user)
      url_params = session_control_url_params(user)

      if user.allow_multi_session?
        link_to l(:button_set_single_session),
                session_control_path(url_params.merge(allow_multi_session: '0')),
                method: :patch,
                class: 'icon icon-user'
      else
        link_to l(:button_set_multi_session),
                session_control_path(url_params.merge(allow_multi_session: '1')),
                method: :patch,
                class: 'icon icon-group'
      end
    end

    def session_control_kick_link(user)
      return if user == User.current

      link_to l(:button_kick_offline),
              session_control_kick_path(session_control_url_params(user)),
              method: :post,
              class: 'icon icon-link-break',
              data: { confirm: l(:text_kick_offline_confirm, login: user.login) }
    end

    def session_control_url_params(user)
      {
        id: user.id,
        status: params[:status],
        multi_session: params[:multi_session],
        name: params[:name],
        group_id: params[:group_id],
        twofa: params[:twofa],
        page: params[:page]
      }.compact
    end
  end
end
