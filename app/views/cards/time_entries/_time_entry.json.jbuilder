json.(time_entry, :id, :duration_hours, :duration_minutes, :activity, :done, :project_id, :created_at, :updated_at)
json.formatted_duration time_entry.formatted_duration
json.card_id time_entry.card_id
json.creator_id time_entry.creator_id
