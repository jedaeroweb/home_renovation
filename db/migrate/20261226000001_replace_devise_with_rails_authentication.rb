class ReplaceDeviseWithRailsAuthentication < ActiveRecord::Migration[8.1]
  def change
    # Devise 와 has_secure_password 모두 bcrypt 를 사용하므로 기존 비밀번호가 그대로 유지된다.
    rename_column :users, :encrypted_password, :password_digest
    rename_column :admins, :encrypted_password, :password_digest

    create_table :sessions do |t|
      t.references :user, null: false
      t.string :ip_address
      t.string :user_agent
      t.timestamps
    end

    create_table :admin_sessions do |t|
      t.references :admin, null: false
      t.string :ip_address
      t.string :user_agent
      t.timestamps
    end
  end
end
