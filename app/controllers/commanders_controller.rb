class CommandersController < ApplicationController
  before_action :authenticate_user!, only: [:new, :create, :retire]
  before_action :set_galaxy
  before_action :require_gm, only: [:new, :create, :retire]

  def index
    @commanders = @galaxy.commanders.includes(:user).order(:name)
  end

  def new
    @commander = @galaxy.commanders.build
  end

  def create
    @commander = @galaxy.commanders.build(commander_params)
    if @commander.save
      redirect_to galaxy_commanders_path(@galaxy), notice: "Commander created."
    else
      render :new
    end
  end

  def retire
    commander = @galaxy.commanders.find(params[:id])
    commander.retired!
    redirect_to galaxy_commanders_path(@galaxy),
      notice: "#{commander.name} retired."
  end

  private

  def set_galaxy
    @galaxy = Galaxy.find(params[:galaxy_id])
  end

  def require_gm
    require_gm!(@galaxy, "Only the GM can add commanders.")
  end

  def commander_params
    params.require(:commander).permit(:name, :user_id)
  end
end