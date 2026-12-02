class ShipsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_context
  before_action :require_gm

  def create
    @ship = @fleet.ships.build(create_params)
    if @ship.save
      redirect_to galaxy_fleet_path(@galaxy, @fleet),
        notice: "#{@ship.display_name} added."
    else
      redirect_to galaxy_fleet_path(@galaxy, @fleet),
        alert: "Couldn't add ship: #{@ship.errors.full_messages.to_sentence}"
    end
  end

  def update
    if @ship.update(update_params)
      redirect_to galaxy_fleet_path(@galaxy, @fleet),
        notice: "#{@ship.display_name} updated."
    else
      redirect_to galaxy_fleet_path(@galaxy, @fleet),
        alert: "Couldn't update ship: #{@ship.errors.full_messages.to_sentence}"
    end
  end

  # A real delete, for mistakes. Normal destruction in play is a status change.
  def destroy
    @ship.destroy
    redirect_to galaxy_fleet_path(@galaxy, @fleet),
      notice: "#{@ship.display_name} deleted."
  end

  private

  # Ships are created under a fleet (fleet_id in the URL) but updated and
  # deleted by their own id. Either way, the galaxy comes from the fleet
  # itself, so the GM check can't be sidestepped by editing the URL.
  def set_context
    if params[:fleet_id]
      @fleet = Fleet.find(params[:fleet_id])
    else
      @ship = Ship.find(params[:id])
      @fleet = @ship.fleet
    end
    @galaxy = @fleet.galaxy
  end

  def require_gm
    require_gm!(@galaxy, "Only the GM can change ships.")
  end

  def create_params
    params.require(:ship).permit(:ship_design_id, :name)
  end

  # Status is only accepted if it's one of the real statuses.
  def update_params
    permitted = params.require(:ship).permit(:name, :status)
    permitted.delete(:status) unless Ship.statuses.key?(permitted[:status])
    permitted
  end
end
