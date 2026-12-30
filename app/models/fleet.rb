class Fleet < ApplicationRecord
  belongs_to :commander
  belongs_to :origin_system, class_name: "System"
  belongs_to :destination_system, class_name: "System"

  has_many :ships, dependent: :destroy
  belongs_to :flagship, class_name: "Ship", optional: true
  belongs_to :construction_target, class_name: "Structure", optional: true

  delegate :galaxy, to: :commander

  before_validation :normalize_cargo
  before_validation :default_blank_distance

  validates :name, presence: true, uniqueness: { scope: :commander_id }
  validates :distance_remaining, :credits, :bioplasm,
    numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validate :location_consistent
  validate :systems_in_commanders_galaxy
  validate :cargo_well_formed
  validate :flagship_in_this_fleet
  validate :construction_target_here

  def flagship_destroyed?
    flagship.present? && flagship.status_destroyed?
  end

  # A fleet in a system has the same origin and destination, and 0 distance left.
  def in_system?
    distance_remaining.to_i.zero?
  end

  def in_transit?
    !in_system?
  end

  COURIER_SPEED = 5

  def speed
    jump_powers = ships.in_play.includes(:ship_design).map(&:jump_power)
    jump_powers.empty? ? COURIER_SPEED : jump_powers.min
  end

  # Everything except destroyed ships. Disabled ships still count.
  def ships_in_play
    ships.in_play.includes(:ship_design).order(:id)
  end

  def destroyed_ships
    ships.status_destroyed.includes(:ship_design).order(:id)
  end

  # Total units of cargo carried. Credits and bioplasm are weightless,
  # so only the cargo hash counts.
  def cargo_used
    cargo.values.sum
  end

  # Disabled ships keep their capacity, since the rules only reduce
  # attacks, Jump Power, Mining, and Construction. Destroyed ships don't count.
  def cargo_capacity
    ships_in_play.sum(&:cargo_capacity)
  end

  # Total Construction rating of ships in play. Ship#construction already
  # reads 0 for disabled ships and for a fleet out of bioplasm.
  def construction_rating
    ships_in_play.sum(&:construction)
  end

  private

  # Same cleanup as ShipDesign#resource_costs: lowercase names, spaces become underscores.
  def normalize_cargo
    return unless cargo.is_a?(Hash)
    self.cargo = cargo.each_with_object({}) do |(resource, amount), result|
      result[resource.to_s.strip.downcase.gsub(/\s+/, "_")] = amount
    end
  end

  # A cleared distance field means "arrived", so treat blank as 0.
  def default_blank_distance
    self.distance_remaining = 0 if distance_remaining.nil?
  end

  # Origin and destination are the same system exactly when no distance remains.
  def location_consistent
    return if origin_system.nil? || destination_system.nil? || distance_remaining.nil?
    if origin_system == destination_system && distance_remaining != 0
      errors.add(:distance_remaining, "must be 0 when origin and destination are the same system")
    elsif origin_system != destination_system && distance_remaining.zero?
      errors.add(:distance_remaining, "must be more than 0 when origin and destination differ")
    end
  end

  def systems_in_commanders_galaxy
    return if commander.nil?
    [origin_system, destination_system].compact.uniq.each do |system|
      unless system.galaxy_id == commander.galaxy_id
        errors.add(:base, "#{system.name} isn't in this commander's galaxy")
      end
    end
  end

  def cargo_well_formed
    unless cargo.is_a?(Hash)
      errors.add(:cargo, "must be a set of resource amounts")
      return
    end
    cargo.each do |resource, amount|
      unless resource.to_s.match?(/\A[a-z][a-z0-9_]*\z/)
        errors.add(:cargo, "has an invalid resource name: #{resource}")
      end
      unless amount.is_a?(Integer) && amount >= 0
        errors.add(:cargo, "amount for #{resource} must be a whole number, 0 or more")
      end
    end
  end

  def flagship_in_this_fleet
    return if flagship.nil?
    errors.add(:flagship, "must be a ship in this fleet") unless flagship.fleet_id == id
  end

  # A fleet can only work on a structure in the system it is sitting in.
  def construction_target_here
    return if construction_target.nil?
    if in_transit?
      errors.add(:construction_target, "can't be set while the fleet is in transit")
    elsif construction_target.system_id != origin_system_id
      errors.add(:construction_target, "must be in the fleet's current system")
    end
  end
end
