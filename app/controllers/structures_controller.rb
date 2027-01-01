class StructuresController < ApplicationController
  before_action :authenticate_user!
  before_action :set_galaxy
  before_action :require_gm
  before_action :set_structure, only: [:edit, :update, :start_upgrade]

  def index
    @structures = Structure.joins(:system)
                           .where(systems: { galaxy_id: @galaxy.id })
                           .includes(:system, :owner, :children)
                           .order("systems.name", :kind, :name)
  end

  def new
    @structure = Structure.new(kind: "deposit",
                               system: @galaxy.systems.find_by(id: params[:system_id]))
    load_form_options
  end

  def create
    @structure = Structure.new(structure_params)
    @structure.system = @galaxy.systems.find_by(id: params.dig(:structure, :system_id))
    @structure.data = { "resource" => params[:resource].to_s } if params[:resource].present?
    apply_default_build_total

    saved = false
    Structure.transaction do
      saved = @structure.save
      if saved
        LogEntry.record_structure_event(galaxy: @galaxy, structure: @structure,
          kind: "gm_structure_add",
          summary: "#{@structure.name} added (#{@structure.kind.humanize}, level #{@structure.level}, in #{@structure.system.name})",
          changes: @structure.attributes.slice("kind", "level", "status", "owner_id",
                                               "parent_id", "build_progress", "build_total", "data"))
      end
    end

    if saved
      redirect_to galaxy_structures_path(@galaxy), notice: "#{@structure.name} added."
    else
      load_form_options
      render :new
    end
  end

  def edit
    load_form_options
  end

  def update
    @structure.assign_attributes(structure_params)
    new_system = @galaxy.systems.find_by(id: params.dig(:structure, :system_id))
    @structure.system = new_system if new_system
    if @structure.deposit? || params[:resource].present?
      @structure.data = @structure.data.merge("resource" => params[:resource].to_s)
    end
    @structure.build_progress = 0 if @structure.build_progress.nil?
    @structure.build_total = 0 if @structure.build_total.nil?

    saved = false
    Structure.transaction do
      saved = @structure.save
      if saved
        changes = @structure.saved_changes.slice("name", "kind", "level", "status", "system_id",
          "owner_id", "parent_id", "build_progress", "build_total", "data")
        if changes.any?
          LogEntry.record_structure_event(galaxy: @galaxy, structure: @structure,
            kind: "gm_structure_edit",
            summary: "#{@structure.name} edited (#{changes.keys.map { |k| k.humanize.downcase }.to_sentence})",
            changes: changes)
        end
      end
    end

    if saved
      redirect_to galaxy_structures_path(@galaxy), notice: "#{@structure.name} updated."
    else
      load_form_options
      render :edit
    end
  end

  def start_upgrade
    unless @structure.upgradable?
      redirect_to galaxy_structures_path(@galaxy),
        alert: "#{@structure.name} can't be upgraded right now."
      return
    end

    cost = @structure.next_level_rules[:cost]
    Structure.transaction do
      @structure.start_upgrade!
      LogEntry.record_structure_event(galaxy: @galaxy, structure: @structure,
        kind: "gm_structure_upgrade_start",
        summary: "#{@structure.name}: upgrade to level #{@structure.data['upgrading_to']} started " \
                 "(#{@structure.build_total} BP)",
        changes: @structure.saved_changes.slice("build_progress", "build_total", "data"))
    end

    cost_text = cost.present? ? cost.map { |resource, amount| "#{amount} #{resource}" }.to_sentence : "none"
    redirect_to galaxy_structures_path(@galaxy),
      notice: "Upgrade to level #{@structure.data['upgrading_to']} started. Cost to pay by hand: #{cost_text}."
  end

  private

  def set_galaxy
    @galaxy = Galaxy.find(params[:galaxy_id])
  end

  def set_structure
    @structure = Structure.joins(:system)
                          .where(systems: { galaxy_id: @galaxy.id })
                          .find(params[:id])
  end

  def require_gm
    require_gm!(@galaxy, "Only the GM can manage structures.")
  end

  # The system is set separately in create, so it's checked against this galaxy.
  def structure_params
    params.require(:structure).permit(:kind, :name, :level, :status, :owner_id,
      :parent_id, :build_progress, :build_total)
  end

  # A blank build total means "use the default". A typed number always wins,
  # including 0.
  def apply_default_build_total
    return if params.dig(:structure, :build_total).present?
    level_one = Structure::KINDS.dig(@structure.kind, :levels, 0)
    @structure.build_total =
      @structure.status == "under_construction" && level_one ? level_one[:bp] : 0
  end

  def load_form_options
    @systems = @galaxy.systems.order(:name)
    @commanders = @galaxy.commanders.order(:name)

    deposits = Structure.joins(:system)
                        .where(systems: { galaxy_id: @galaxy.id }, kind: "deposit")
    open = deposits.where(id: Structure.where.missing(:children).select(:id))
    # When editing a mine, keep its own deposit in the list so the picker
    # doesn't blank it out.
    open = open.or(deposits.where(id: @structure.parent_id)) if @structure&.parent_id
    @open_deposits = open.includes(:system).order("systems.name", :name)
  end
end
