class Commander < ApplicationRecord
  belongs_to :user
  belongs_to :galaxy
  has_many :fleets, dependent: :destroy

  enum :status, { active: "active", retired: "retired" }

  validates :name, presence: true, uniqueness: { scope: :galaxy_id }
  validates :user_id,
    uniqueness: {
      scope: :galaxy_id,
      conditions: -> { where(status: "active") },
      message: "already has an active commander in this galaxy"
    },
    if: :active?
end