require_relative "system.rb"
require 'csv'

class Galaxy < ApplicationRecord
  has_many :log_entries, dependent: :delete_all
  has_many :commanders, dependent: :destroy
  has_many :systems, dependent: :destroy
  has_many :users, through: :commanders
  belongs_to :gm,
    class_name: "User",
    foreign_key: :gm_id

  has_many :ship_designs, dependent: :destroy
  has_many :fleets, through: :commanders

  validates :gm, presence: true
  validates :name, presence: true, uniqueness: true
  validates :rings, numericality: {
    greater_than: 0, less_than: 8, only_integer: true
  }

  def systems_by_rings
    current_ring = 0
    result = []
    until current_ring > rings do
      ring_systems = []
      systems.each do |system|
        if system.ring == current_ring
          ring_systems << system
        end
      end
      result << ring_systems
      current_ring += 1
    end
    result
  end
end
