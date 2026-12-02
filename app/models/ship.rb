class Ship < ApplicationRecord
  belongs_to :fleet
  belongs_to :ship_design

  # Prefixed because a plain "destroyed?" would clash with an Active Record
  # method of the same name. The methods are status_active?, status_disabled?,
  # and status_destroyed?.
  enum :status, { active: "active", disabled: "disabled", destroyed: "destroyed" },
    prefix: true

  # Destroyed ships stay in the database as history but don't count for anything.
  scope :in_play, -> { where.not(status: "destroyed") }

  delegate :galaxy, to: :fleet
  delegate :projectile_defense, :beam_defense, :size, :cargo_capacity, to: :ship_design

  validate :design_in_fleets_galaxy

  def display_name
    name.presence || ship_design.name
  end

  # Disabled by damage, or because the fleet has run out of bioplasm.
  # The stored status only ever records damage.
  def effectively_disabled?
    status_disabled? || fleet.bioplasm <= 0
  end

  # A disabled ship keeps its defense scores and Size, but its attacks drop to zero.
  def projectile_attack
    effectively_disabled? ? 0 : ship_design.projectile_attack
  end

  def beam_attack
    effectively_disabled? ? 0 : ship_design.beam_attack
  end

  # A disabled ship's Jump Power drops to 1, but a static defense (0) stays at 0.
  def jump_power
    if effectively_disabled?
      [ship_design.jump_power, 1].min
    else
      ship_design.jump_power
    end
  end

  def mining
    effectively_disabled? ? 0 : ship_design.mining
  end

  def construction
    effectively_disabled? ? 0 : ship_design.construction
  end

  # One hit disables an active ship, and a hit on a disabled ship destroys it.
  # Two hits in a row therefore destroy an active ship outright.
  def take_hit!
    if status_active?
      status_disabled!
    elsif status_disabled?
      status_destroyed!
    end
    self
  end

  private

  def design_in_fleets_galaxy
    return if fleet.nil? || ship_design.nil?
    unless ship_design.galaxy_id == fleet.galaxy.id
      errors.add(:ship_design, "isn't in this fleet's galaxy")
    end
  end
end
