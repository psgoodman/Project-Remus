# Proposes what one day does to a fleet. It only calculates; nothing is saved.
class DayAdvance
  attr_reader :fleet, :origin_system, :destination_system,
              :distance_remaining, :bioplasm, :construction_output

  def initialize(fleet)
    @fleet = fleet
    propose_movement
    propose_upkeep
    propose_construction
  end

  # Was moving before today, and has no distance left after today.
  def arrived?
    fleet.distance_remaining > 0 && distance_remaining.zero?
  end

  def bioplasm_used
    fleet.bioplasm - bioplasm
  end

  def changed?
    distance_remaining != fleet.distance_remaining || bioplasm_used > 0
  end

  private

  def propose_movement
    @origin_system = fleet.origin_system
    @destination_system = fleet.destination_system
    @distance_remaining = fleet.distance_remaining

    return if fleet.in_system?

    @distance_remaining = [fleet.distance_remaining - fleet.speed, 0].max
    @origin_system = fleet.destination_system if @distance_remaining.zero?
  end

  # Each ship in play (disabled ones too) eats bioplasm equal to its size.
  def propose_upkeep
    upkeep = fleet.ships_in_play.sum(&:size)
    @bioplasm = [fleet.bioplasm - upkeep, 0].max
  end

  # BP this fleet adds today. Only counts if the fleet is sitting in the
  # target's system (it can't be in transit) and the target is still in progress.
  # The rating is read at the start of the day, like speed, so a fleet that
  # runs out of bioplasm today still works at full rating today.
  def propose_construction
    target = fleet.construction_target
    @construction_output =
      if target && fleet.in_system? &&
         target.system_id == fleet.origin_system_id && target.in_progress?
        fleet.construction_rating
      else
        0
      end
  end
end
