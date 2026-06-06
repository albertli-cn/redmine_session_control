# frozen_string_literal: true

class AddAllowMultiSessionToUsers < ActiveRecord::Migration[5.2]
  def change
    add_column :users, :allow_multi_session, :boolean, default: false, null: false
  end
end
