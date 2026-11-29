class SystemsController < ApplicationController
  before_action :authenticate_user!, only: [:edit, :update]
  before_action :set_system
  before_action :require_gm, only: [:edit, :update]

  def show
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