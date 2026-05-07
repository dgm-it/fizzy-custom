module Card::TimeTrackable
  extend ActiveSupport::Concern

  included do
    has_many :time_entries, dependent: :destroy
  end
end
