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
    Fleet.transaction do
      galaxy_fleets.each do |fleet|
        advance = DayAdvance.new(fleet)
        next unless advance.changed?
        fleet.update!(
          origin_system: advance.origin_system,
          distance_remaining: advance.distance_remaining,
          bioplasm: advance.bioplasm
        )
        updated += 1
      end
    end
    redirect_to galaxy_advance_day_path(@galaxy),
      notice: "Day advanced. #{updated} #{'fleet'.pluralize(updated)} updated."
  rescue ActiveRecord::RecordInvalid => e
    redirect_to galaxy_advance_day_path(@galaxy),
      alert: "Day not advanced, nothing was saved: #{e.record.name}: #{e.record.errors.full_messages.to_sentence}"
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
end
