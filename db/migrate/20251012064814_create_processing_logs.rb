class CreateProcessingLogs < ActiveRecord::Migration[7.2]
  def change
    create_table :processing_logs do |t|
      t.string :filename, null: false
      t.string :status, null: false, default: 'pending'
      t.string :sender
      t.jsonb :extracted_data, default: {}
      t.text :error_message
      t.datetime :processed_at

      t.timestamps
    end

    add_index :processing_logs, :status
    add_index :processing_logs, :sender
    add_index :processing_logs, :processed_at
    add_index :processing_logs, :created_at
  end
end
