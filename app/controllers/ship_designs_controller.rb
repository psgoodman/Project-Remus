class ShipDesignsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_galaxy
  before_action :require_gm
  before_action :set_ship_design, only: [:edit, :update]

  def index
    @ship_designs = @galaxy.ship_designs.order(:name)
  end

  def new
    @ship_design = @galaxy.ship_designs.build
  end

  def create
    @ship_design = @galaxy.ship_designs.build(create_params)
    @ship_design.resource_costs = parse_resource_costs(params[:resource_costs_text])
    if @ship_design.save
      redirect_to galaxy_ship_designs_path(@galaxy),
        notice: "Design #{@ship_design.name} (#{@ship_design.code}) created."
    else
      render :new
    end
  end

  def edit
  end

  def update
    @ship_design.assign_attributes(update_params)
    if params.key?(:resource_costs_text)
      @ship_design.resource_costs = parse_resource_costs(params[:resource_costs_text])
    end
    if @ship_design.save
      redirect_to galaxy_ship_designs_path(@galaxy), notice: "Design updated."
    else
      render :edit
    end
  end

  private

  def set_galaxy
    @galaxy = Galaxy.find(params[:galaxy_id])
  end

  def set_ship_design
    @ship_design = @galaxy.ship_designs.find(params[:id])
  end

  def require_gm
    require_gm!(@galaxy, "Only the GM can manage ship designs.")
  end

  # Everything can be set when a design is created.
  def create_params
    params.require(:ship_design).permit(
      :name, :code, :description, :special_modules,
      :projectile_attack, :projectile_defense, :beam_attack, :beam_defense,
      :jump_power, :mining, :construction, :size, :cargo_capacity,
      :purchase_price, :build_days
    )
  end

  # Stats are locked after creation, so they aren't accepted here.
  def update_params
    params.require(:ship_design).permit(
      :name, :code, :description, :special_modules,
      :purchase_price, :build_days
    )
  end

  # Turns text like "ore: 120" (one resource per line) into a hash.
  # A line with a missing or non-numeric amount is kept as-is, so the
  # model's validation rejects it with a readable message.
  def parse_resource_costs(text)
    text.to_s.lines.map(&:strip).reject(&:empty?).each_with_object({}) do |line, costs|
      name, amount = line.split(/[:=]/, 2).map(&:strip)
      costs[name] = Integer(amount.to_s, 10, exception: false) || amount
    end
  end
end