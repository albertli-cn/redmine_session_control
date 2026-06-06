# frozen_string_literal: true

RedmineApp::Application.routes.draw do
  patch 'session_control', to: 'session_control#update'
  post 'session_control/kick', to: 'session_control#kick'
end
