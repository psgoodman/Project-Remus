class ShipDesign < ApplicationRecord
  CODE_ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789".chars.freeze # no I, O, 0, 1
  CODE_LENGTH = 8

  # Fixed once a design exists, because ships built from it depend on these.
  LOCKED_ATTRIBUTES = %w[
    projectile_attack projectile_defense beam_attack beam_defense
    jump_power mining construction size cargo_capacity
  ].freeze

  belongs_to :galaxy
  belongs_to :creator, class_name: "Commander", optional: true

  # A ship with 0 Defense would be destroyed by zero damage, so 1 is the floor.
  attribute :projectile_defense, :integer, default: 1
  attribute :beam_defense, :integer, default: 1

  before_validation :normalize_code
  before_validation :normalize_resource_costs
  before_validation :fill_defaults, on: :create

  validates :name, presence: true, uniqueness: { scope: :galaxy_id }
  validates :code, presence: true, uniqueness: { scope: :galaxy_id },
    format: { with: /\A[A-Z0-9][A-Z0-9-]*\z/, message: "can only contain letters, numbers, and hyphens, and must start with a letter or number" }
  validates :projectile_attack, :beam_attack, :jump_power, :mining,
    :construction, :cargo_capacity,
    numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :projectile_defense, :beam_defense, :size,
    numericality: { only_integer: true, greater_than_or_equal_to: 1 }
  validates :purchase_price, :build_days,
    numericality: { only_integer: true, greater_than_or_equal_to: 0 },
    allow_nil: true
  validate :resource_costs_well_formed
  validate :locked_attributes_unchanged, on: :update

  # Default Size: the sum of the other scores, with Construction counting double.
  def default_size
    projectile_attack + projectile_defense + beam_attack + beam_defense +
      jump_power + mining + (construction * 2)
  end

  private

  # Runs on every save, so a typed or edited code is always stored the same way.
  def normalize_code
    self.code = code.to_s.strip.upcase.presence
  end

  # Resource names are stored lowercase, with spaces turned into underscores.
  # If two names collapse to the same key (say "Ore" and "ore"), the later one wins.
  def normalize_resource_costs
    return unless resource_costs.is_a?(Hash)
    self.resource_costs = resource_costs.each_with_object({}) do |(resource, amount), result|
      result[resource.to_s.strip.downcase.gsub(/\s+/, "_")] = amount
    end
  end

  def fill_defaults
    self.code ||= generate_code
    self.size ||= default_size
    self.cargo_capacity ||= size
  end

  def generate_code
    loop do
      candidate = Array.new(CODE_LENGTH) { CODE_ALPHABET.sample }.join
      return candidate unless ShipDesign.exists?(galaxy_id: galaxy_id, code: candidate)
    end
  end

  def resource_costs_well_formed
    unless resource_costs.is_a?(Hash)
      errors.add(:resource_costs, "must be a set of resource amounts")
      return
    end
    resource_costs.each do |resource, amount|
      unless resource.to_s.match?(/\A[a-z][a-z0-9_]*\z/)
        errors.add(:resource_costs, "has an invalid resource name: #{resource}")
      end
      unless amount.is_a?(Integer) && amount >= 0
        errors.add(:resource_costs, "amount for #{resource} must be a whole number, 0 or more")
      end
    end
  end

  def locked_attributes_unchanged
    (changed & LOCKED_ATTRIBUTES).each do |attribute|
      errors.add(attribute, "can't be changed after a design is created")
    end
  end
end