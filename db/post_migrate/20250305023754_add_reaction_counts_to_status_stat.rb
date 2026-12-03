# frozen_string_literal: true

class AddReactionCountsToStatusStat < ActiveRecord::Migration[8.0]
  disable_ddl_transaction!

  def up
    # Only reacted statuses need a counter, and many of them have no
    # status_stats row yet, so upsert one per reacted status
    safety_assured do
      execute <<~SQL.squish
        INSERT INTO status_stats (status_id, reactions_count, created_at, updated_at)
        SELECT status_id, count(*), now(), now()
        FROM status_reactions
        GROUP BY status_id
        ON CONFLICT (status_id) DO UPDATE
        SET reactions_count = EXCLUDED.reactions_count, updated_at = EXCLUDED.updated_at
      SQL
    end
  end

  def down
    StatusStat.unscoped.in_batches.update_all(reactions_count: 0)
  end
end
