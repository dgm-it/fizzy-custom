class TimeEntry < ApplicationRecord
  belongs_to :account, default: -> { card.account }
  belongs_to :card, touch: true
  belongs_to :creator, class_name: "User", default: -> { Current.user }

  validates :duration_hours,   numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :duration_minutes, numericality: { only_integer: true, in: 0..59 }
  validate  :total_duration_must_be_positive

  scope :chronologically, -> { order(created_at: :asc, id: :asc) }

  def formatted_duration
    parts = []
    parts << "#{duration_hours}h"  if duration_hours  > 0
    parts << "#{duration_minutes}m" if duration_minutes > 0
    parts.presence&.join(" ") || "0m"
  end

  private
    def total_duration_must_be_positive
      return if duration_hours.nil? || duration_minutes.nil?
      errors.add(:base, "Duration must be at least 1 minute") if duration_hours * 60 + duration_minutes < 1
    end
end
