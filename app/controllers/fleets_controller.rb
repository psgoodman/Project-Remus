class FleetsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_galaxy
  before_action :require_gm
  before_action :set_fleet, only: [:show, :edit, :update]
  before_action :load_construction_targets, only: [:edit, :update]

  def index
    @fleets = @galaxy.fleets.order(:name)
  end

  def show
    @ships_in_play = @fleet.ships_in_play.to_a
    @destroyed_ships = @fleet.destroyed_ships.to_a
    @ship_designs = @galaxy.ship_designs.order(:name)
  end

  def new
    @fleet = Fleet.new
  end

  def create
    @fleet = Fleet.new(fleet_params)
    @fleet.cargo = parse_cargo(params[:cargo_text]) if params.key?(:cargo_text)
    if commander_in_galaxy? && @fleet.save
      redirect_to galaxy_fleet_path(@galaxy, @fleet),
        notice: "Fleet #{@fleet.name} (#{@fleet.commander.name}) created."
    else
      render :new
    end
  end

  def edit
  end

  def update
    @fleet.assign_attributes(fleet_params)
    @fleet.cargo = parse_cargo(params[:cargo_text]) if params.key?(:cargo_text)
    saved = false
    if commander_in_galaxy?
      Fleet.transaction do
        saved = @fleet.save
        if saved
          LogEntry.record_fleet_change(galaxy: @galaxy, fleet: @fleet, kind: "gm_edit")
        end
      end
    end
    if saved
      redirect_to galaxy_fleet_path(@galaxy, @fleet), notice: "Fleet updated."
    else
      render :edit
    end
  end

  private

  def set_galaxy
    @galaxy = Galaxy.find(params[:galaxy_id])
  end

  def set_fleet
    @fleet = @galaxy.fleets.find(params[:id])
  end

  def load_construction_targets
    @construction_targets = construction_target_options
  end

  # Structures a fleet could work on: in its current system, and still being
  # built or upgraded. Empty for a new fleet or one in transit.
  def construction_target_options
    return Structure.none if @fleet.nil? || @fleet.new_record? || @fleet.in_transit?
    Structure.where(system_id: @fleet.origin_system_id)
             .where("status = 'under_construction' OR data ? 'upgrading_to'")
             .order(:name)
  end

  def require_gm
    require_gm!(@galaxy, "Only the GM can access full fleet info.")
  end

  def commander_in_galaxy?
    return true if @fleet.commander.nil? || @fleet.commander.galaxy_id == @galaxy.id
    @fleet.errors.add(:commander, "isn't in this galaxy")
    false
  end

  def fleet_params
    params.require(:fleet).permit(
      :name, :commander_id, :origin_system_id, :destination_system_id, :distance_remaining,
      :credits, :bioplasm, :standing_orders, :flagship_id, :construction_target_id
    )
  end

  # Turns text like "ore: 120" (one resource per line) into a hash.
  # A line with a missing or non-numeric amount is kept as-is, so the
  # model's validation rejects it with a readable message.
  def parse_cargo(text)
    text.to_s.lines.map(&:strip).reject(&:empty?).each_with_object({}) do |line, costs|
      name, amount = line.split(/[:=]/, 2).map(&:strip)
      costs[name] = Integer(amount.to_s, 10, exception: false) || amount
    end
  end
end
