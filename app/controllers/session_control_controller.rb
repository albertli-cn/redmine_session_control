# frozen_string_literal: true

class SessionControlController < ApplicationController
  before_action :require_admin
  before_action :find_user, only: [:update, :kick]

  require_sudo_mode :update, :kick

  def update
    @user.allow_multi_session = params[:allow_multi_session] == '1'
    if @user.save
      flash[:notice] = l(:notice_session_control_updated, login: @user.login)
    else
      flash[:error] = l(:error_session_control_update_failed, login: @user.login)
    end
    redirect_to users_path(session_control_redirect_params)
  end

  def kick
    if @user == User.current
      flash[:error] = l(:error_session_control_cannot_kick_self)
    else
      @user.session_control_kick_offline!
      flash[:notice] = l(:notice_session_control_kicked, login: @user.login)
    end
    redirect_to users_path(session_control_redirect_params)
  end

  private

  def find_user
    @user = User.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render_404
  end

  def session_control_redirect_params
    params.permit(:status, :multi_session, :name, :group_id, :twofa, :page).to_h.compact
  end
end
