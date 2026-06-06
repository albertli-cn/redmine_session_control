# frozen_string_literal: true

require 'redmine'

Redmine::Plugin.register :redmine_session_control do
  name 'Redmine Session Control plugin'
  author 'Albert'
  description 'Per-user single/multi-device login control with admin kick-offline'
  version '1.0.0'
  url 'https://github.com/albertli-cn/redmine_session_control'
  author_url 'https://github.com/albertli-cn'
  requires_redmine version_or_higher: '5.0.0'

  settings default: {
    'default_allow_multi_session' => '0'
  }, partial: 'redmine_session_control/settings'
end

require_relative 'lib/redmine_session_control/user_patch'
require_relative 'lib/redmine_session_control/user_class_patch'
require_relative 'lib/redmine_session_control/token_patch'
require_relative 'lib/redmine_session_control/users_controller_patch'
require_relative 'lib/redmine_session_control/session_control_helper'
require_relative 'lib/redmine_session_control/user_import_patch'
require_relative 'lib/redmine_session_control/users_helper_patch'
require_relative 'lib/redmine_session_control/imports_controller_patch'
require_relative 'lib/redmine_session_control/hooks'

# Redmine 5 already loads init.rb inside to_prepare (see lib/redmine/plugin_loader.rb).
# Applying patches here directly; do not wrap in another to_prepare or they will not
# run until the next reload (never in production).
User.include RedmineSessionControl::UserPatch unless User.included_modules.include?(RedmineSessionControl::UserPatch)
User.singleton_class.prepend RedmineSessionControl::UserClassPatch unless User.singleton_class.ancestors.include?(RedmineSessionControl::UserClassPatch)
Token.prepend RedmineSessionControl::TokenPatch unless Token.ancestors.include?(RedmineSessionControl::TokenPatch)
RedmineSessionControl::UsersControllerPatch.apply!
UsersHelper.include RedmineSessionControl::SessionControlHelper unless UsersHelper.included_modules.include?(RedmineSessionControl::SessionControlHelper)
UsersHelper.prepend RedmineSessionControl::UsersHelperPatch unless UsersHelper.ancestors.include?(RedmineSessionControl::UsersHelperPatch)
ImportsController.prepend RedmineSessionControl::ImportsControllerPatch unless ImportsController.ancestors.include?(RedmineSessionControl::ImportsControllerPatch)
