class CreateEmailFiles < ActiveRecord::Migration[7.2]
  def change
    create_table :email_files do |t|
      t.string :filename, null: false
      t.text :raw_content, null: false
      t.references :customer, foreign_key: true
      t.references :processing_log, foreign_key: true, null: false

      t.timestamps
    end

    add_index :email_files, :filename
  end
end
