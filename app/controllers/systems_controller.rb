class SystemsController < ApplicationController
  before_action :authenticate_user!, only: [:edit, :update]
  before_action :set_system
  before_action :require_gm, only: [:edit, :update]

  def show
    return unless gm_or_admin?(@system.galaxy)

    @structures = @system.structures.includes(:owner, :children).order(:kind, :name)
    @fleets_present = Fleet.where(origin_system_id: @system.id, destination_system_id: @system.id)
                           .includes(:commander).order(:name)
    @fleets_inbound = Fleet.where(destination_system_id: @system.id)
                           .where.not(origin_system_id: @system.id)
                           .includes(:commander, :origin_system).order(:distance_remaining, :name)
  end

  def edit
  end

  def update
    if @system.update(system_params)
      redirect_to galaxy_system_path(@system.galaxy, @system)
    else
      render :edit
    end
  end

  private

  def set_system
    @system = System.find(params[:id])
  end

  def require_gm
    require_gm!(@system.galaxy, "Only the GM can edit systems.")
  end

  def system_params
    params.require(:system).permit(:name, :ore_reserves)
  end
end
