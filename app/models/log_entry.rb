class LogEntry < ApplicationRecord
  belongs_to :galaxy
  belongs_to :subject, polymorphic: true, optional: true

  validates :subject_name, :kind, :summary, presence: true
  validates :game_day, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  scope :newest_first, -> { order(game_day: :desc, id: :desc) }

  FLEET_FIELDS = %w[
    name commander_id origin_system_id destination_system_id distance_remaining
    credits bioplasm cargo standing_orders flagship_id construction_target_id
  ].freeze

  # Call right after a successful fleet save: it reads fleet.saved_changes.
  # Writes nothing (and returns nil) if no logged field changed. Pass a
  # summary to override the generated one (Advance Day does this).
  def self.record_fleet_change(galaxy:, fleet:, kind:, game_day: galaxy.game_day, summary: nil)
    changes = fleet.saved_changes.slice(*FLEET_FIELDS)
    return nil if changes.empty?
    galaxy.log_entries.create!(
      subject: fleet,
      subject_name: fleet.name,
      game_day: game_day,
      kind: kind,
      changes_data: changes,
      summary: summary || describe_fleet_changes(changes)
    )
  end

  def self.describe_fleet_changes(changes)
    changes.map { |field, (old, new)| describe_fleet_field(field, old, new) }
           .join("; ").sub(/\A./, &:upcase)
  end

  def self.describe_fleet_field(field, old, new)
    case field
    when "name"                   then "renamed from #{old} to #{new}"
    when "commander_id"           then "commander #{record_name(Commander, old)} to #{record_name(Commander, new)}"
    when "origin_system_id"       then "origin #{record_name(System, old)} to #{record_name(System, new)}"
    when "destination_system_id"  then "destination #{record_name(System, old)} to #{record_name(System, new)}"
    when "flagship_id"            then "flagship #{ship_name(old)} to #{ship_name(new)}"
    when "construction_target_id" then "construction target #{record_name(Structure, old)} to #{record_name(Structure, new)}"
    when "standing_orders"        then "standing orders changed"
    when "cargo"                  then "cargo: #{cargo_diff(old, new)}"
    else "#{field.humanize.downcase} #{old} to #{new}"
    end
  end

  def self.record_name(model, id)
    return "none" if id.nil?
    model.find_by(id: id)&.name || "unknown (id #{id})"
  end

  def self.ship_name(id)
    return "none" if id.nil?
    Ship.find_by(id: id)&.display_name || "unknown (id #{id})"
  end

  def self.cargo_diff(old, new)
    old = old || {}
    new = new || {}
    (old.keys | new.keys).sort.filter_map do |resource|
      "#{resource} #{old[resource].to_i} to #{new[resource].to_i}" if old[resource] != new[resource]
    end.join(", ")
  end

  # Call right after a successful ship save: it reads ship.saved_changes.
  # Logged against the ship's fleet. Writes nothing if only the name's
  # blankness changed ("" vs nil) or nothing changed at all.
  def self.record_ship_update(galaxy:, ship:, kind: "gm_ship_edit", game_day: galaxy.game_day)
    changes = ship.saved_changes.slice("name", "status")
    if changes["name"] && changes["name"].map(&:presence).uniq.size == 1
      changes.delete("name")
    end
    return nil if changes.empty?

    parts = changes.map do |field, (old, new)|
      if field == "name"
        "renamed from #{old.presence || 'unnamed'} to #{new.presence || 'unnamed'}"
      else
        "status #{old} to #{new}"
      end
    end
    record_ship_event(galaxy: galaxy, ship: ship, kind: kind, game_day: game_day,
      summary: "#{ship.display_name}: #{parts.join('; ')}",
      changes: { "ship_id" => ship.id, "changes" => changes })
  end

  # For events that aren't a simple field change (added, deleted).
  def self.record_ship_event(galaxy:, ship:, kind:, summary:, changes: {}, game_day: galaxy.game_day)
    galaxy.log_entries.create!(
      subject: ship.fleet,
      subject_name: ship.fleet.name,
      game_day: game_day,
      kind: kind,
      changes_data: changes,
      summary: summary
    )
  end

  # For structure events (created, edited, deleted). Logged against the
  # structure itself, with the summary written by the caller.
  def self.record_structure_event(galaxy:, structure:, kind:, summary:, changes: {}, game_day: galaxy.game_day)
    galaxy.log_entries.create!(
      subject: structure,
      subject_name: structure.name,
      game_day: game_day,
      kind: kind,
      changes_data: changes,
      summary: summary
    )
  end

  private_class_method :describe_fleet_field, :record_name, :ship_name, :cargo_diff
end
