class System < ApplicationRecord

  belongs_to :galaxy
  has_many :structures, dependent: :delete_all
  has_many :destination_links, class_name: "Link",
    foreign_key: :destination_system_id, dependent: :destroy
  has_many :origin_links, class_name: "Link",
    foreign_key: :origin_system_id, dependent: :destroy
  has_many :linked_systems, class_name: "System",
    foreign_key: :destination_system_id,
    through: :destination_links,
    source: :origin_system

  validates :name, presence: true, uniqueness: {scope: :galaxy_id}
  validates :galaxy_id, presence: true

  def add_link(other_system, length)
    if other_system.class == System
      destination_links.create!(origin_system: other_system, length: length)
    end
  end
end
