class AdvanceDaysController < ApplicationController
  before_action :authenticate_user!
  before_action :set_galaxy
  before_action :require_gm

  def show
    @advances = galaxy_fleets.map { |fleet| DayAdvance.new(fleet) }
  end

  # Recomputes each fleet's day at the moment of the click, then saves the
  # changes all together. If any fleet fails to save, none of them are saved.
  def create
    updated = 0
    day = @galaxy.game_day
    Fleet.transaction do
      galaxy_fleets.each do |fleet|
        advance = DayAdvance.new(fleet)
        next unless advance.changed?
        summary = advance_summary(advance)
        fleet.update!(
          origin_system: advance.origin_system,
          distance_remaining: advance.distance_remaining,
          bioplasm: advance.bioplasm
        )
        LogEntry.record_fleet_change(galaxy: @galaxy, fleet: fleet, kind: "advance_day",
          game_day: day, summary: summary)
        updated += 1
      end
      @galaxy.increment!(:game_day)
    end
    redirect_to galaxy_advance_day_path(@galaxy),
      notice: "Day advanced to day #{@galaxy.game_day}. #{updated} #{'fleet'.pluralize(updated)} updated."
  rescue ActiveRecord::RecordInvalid => e
    name = e.record.try(:name) || e.record.try(:subject_name)
    redirect_to galaxy_advance_day_path(@galaxy),
      alert: "Day not advanced, nothing was saved: #{name}: #{e.record.errors.full_messages.to_sentence}"
  end

  private

  def galaxy_fleets
    Fleet.joins(:commander)
         .where(commanders: { galaxy_id: @galaxy.id })
         .includes(:commander, :origin_system, :destination_system)
         .order(:name)
  end

  def set_galaxy
    @galaxy = Galaxy.find(params[:galaxy_id])
  end

  def require_gm
    require_gm!(@galaxy, "Only the GM can advance the day.")
  end

  # A one-line description of what the day does to a fleet, for the log.
  # Built before saving, while the fleet still holds its old values.
  def advance_summary(advance)
    fleet = advance.fleet
    parts = []
    if advance.arrived?
      parts << "Arrives at #{advance.origin_system.name}"
    elsif advance.distance_remaining != fleet.distance_remaining
      parts << "Distance #{fleet.distance_remaining} to #{advance.distance_remaining}"
    end
    parts << "bioplasm #{fleet.bioplasm} to #{advance.bioplasm}" if advance.bioplasm_used > 0
    parts.join("; ").sub(/\A./, &:upcase)
  end
end
