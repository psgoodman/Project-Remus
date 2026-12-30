class AdvanceDaysController < ApplicationController
  before_action :authenticate_user!
  before_action :set_galaxy
  before_action :require_gm

  def show
    @advances = galaxy_fleets.map { |fleet| DayAdvance.new(fleet) }
    @structure_advances = StructureAdvance.from_advances(@advances)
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
      apply_construction(day)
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

  # Saves each worked-on structure's new progress. A structure that completes
  # goes online (or gains a level, for an upgrade), and every fleet working on
  # it is cleared from the target. Each structure change is logged.
  def apply_construction(day)
    # Rebuilt from the database here, so it uses the fleets as just saved.
    advances = galaxy_fleets.map { |fleet| DayAdvance.new(fleet) }
    StructureAdvance.from_advances(advances).each do |sa|
      structure = sa.structure
      summary = "#{structure.name}: build progress #{structure.build_progress} to #{sa.build_progress}"
      structure.build_progress = sa.build_progress

      if sa.completes?
        if sa.upgrade?
          structure.level = sa.new_level
          structure.data = structure.data.except("upgrading_to")
          summary += "; upgrade complete, now level #{structure.level}"
        else
          structure.status = "online"
          summary += "; construction complete"
        end
        structure.build_progress = 0
        structure.build_total = 0
      end
      summary += "; #{sa.surplus} BP surplus unused" if sa.surplus > 0

      changes = structure.changes.slice("build_progress", "build_total", "status", "level", "data")
      structure.save!
      if sa.completes?
        sa.advances.each { |a| a.fleet.update!(construction_target: nil) }
      end
      LogEntry.record_structure_event(galaxy: @galaxy, structure: structure,
        kind: "advance_day_construction", summary: summary, changes: changes, game_day: day)
    end
  end
end
