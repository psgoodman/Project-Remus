class Structure < ApplicationRecord
  belongs_to :system
  belongs_to :owner, class_name: "Commander", optional: true
  belongs_to :parent, class_name: "Structure", optional: true
  has_many :children, class_name: "Structure", foreign_key: :parent_id

  STATUSES = %w[under_construction online].freeze

  # Fixed rules for each kind. levels[0] is the cost to build it (level 1);
  # levels[n] is the cost to upgrade to level n + 1. A kind with no cost
  # (cost: nil) can't be built; it just exists. Extra keys (slots, max_size,
  # capacity, output) are the rules that apply at that level.
  KINDS = {
    "deposit" => {
      needs_parent: false,
      levels: [{ cost: nil, bp: 0 }]
    },
    "mine" => {
      needs_parent: true,
      levels: [{ cost: { "ore" => 25 }, bp: 15, output: 10, capacity: 40 }]
    },
    "shipyard" => {
      needs_parent: false,
      levels: [
        { cost: { "ore" => 75 },                 bp: 30, slots: 2, max_size: 15 },
        { cost: { "ore" => 100 },                bp: 40, slots: 3, max_size: 40 },
        { cost: { "ore" => 100, "cobalt" => 5 }, bp: 40, slots: 4, max_size: 100 }
      ]
    },
    "warp_gate" => {
      needs_parent: false,
      levels: [{ cost: { "ore" => 250, "credits" => 5000, "cobalt" => 10,
                         "thorium" => 10, "xenon" => 10 }, bp: 150 }]
    },
    "ansible_beacon" => {
      needs_parent: false,
      levels: [{ cost: { "ore" => 50, "xenon" => 5 }, bp: 50 }]
    },
    "custom" => {
      needs_parent: false,
      levels: [{ cost: nil, bp: 0 }]
    }
  }.freeze

  before_validation :normalize_data

  validates :name, presence: true
  validates :kind, inclusion: { in: KINDS.keys }
  validates :status, inclusion: { in: STATUSES }
  validates :build_progress, :build_total,
    numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :level, numericality: { only_integer: true, greater_than_or_equal_to: 1 }
  validate :level_in_range
  validate :owner_in_systems_galaxy
  validate :parent_rules
  validate :deposit_has_resource

  delegate :galaxy, to: :system

  def deposit?
    kind == "deposit"
  end

  def resource
    data["resource"]
  end

  # A deposit is occupied while anything is built on it.
  def occupied?
    deposit? && children.any?
  end

  # What the Status column shows. Occupied only applies to deposits.
  def status_label
    return "Occupied" if occupied?
    status.humanize
  end

  # Being built for the first time, or being upgraded while online.
  def in_progress?
    status == "under_construction" || data.key?("upgrading_to")
  end

  # Online, not already being upgraded, and not at the top level.
  def upgradable?
    status == "online" && !in_progress? && next_level_rules.present?
  end

  # Starts an upgrade project: the structure keeps working at its current
  # level while progress accumulates toward the next one.
  def start_upgrade!
    rules = next_level_rules
    raise ArgumentError, "#{name} can't be upgraded" unless upgradable?
    update!(
      data: data.merge("upgrading_to" => level + 1),
      build_progress: 0,
      build_total: rules[:bp]
    )
  end

  # The rules for this structure's current level (what it can do right now).
  def level_rules
    KINDS.dig(kind, :levels, level - 1)
  end

  # The rules for the next level up, or nil if it's already at the top.
  def next_level_rules
    KINDS.dig(kind, :levels, level)
  end

  def max_level
    KINDS.dig(kind, :levels)&.size
  end

  private

  def normalize_data
    self.data = {} unless data.is_a?(Hash)
    if data["resource"].is_a?(String)
      data["resource"] = data["resource"].strip.downcase.gsub(/\s+/, "_")
    end
  end

  def level_in_range
    return if max_level.nil? || level.nil?
    if level > max_level
      errors.add(:level, "can't be more than #{max_level} for a #{kind}")
    end
  end

  def owner_in_systems_galaxy
    return if owner.nil? || system.nil?
    unless owner.galaxy_id == system.galaxy_id
      errors.add(:owner, "isn't in this system's galaxy")
    end
  end

  # A mine sits on a deposit in the same system, and a deposit holds one mine.
  def parent_rules
    rules = KINDS[kind]
    return if rules.nil?
    if rules[:needs_parent] && parent.nil?
      errors.add(:parent, "is required for a #{kind}")
      return
    end
    return if parent.nil?
    errors.add(:parent, "must be a deposit") unless parent.deposit?
    errors.add(:parent, "must be in the same system") unless parent.system_id == system_id
    others = Structure.where(parent_id: parent_id).where.not(id: id)
    errors.add(:parent, "already has a structure on it") if others.exists?
  end

  def deposit_has_resource
    return unless deposit?
    errors.add(:data, "needs a resource for a deposit") if resource.blank?
  end
end
