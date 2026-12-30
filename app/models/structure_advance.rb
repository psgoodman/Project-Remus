# Proposes what one day does to a structure that fleets are working on.
# It only calculates; nothing is saved. Fleets' outputs are added together
# here, because completion and surplus depend on the combined total.
class StructureAdvance
  attr_reader :structure, :advances, :output, :build_progress, :surplus

  # One StructureAdvance per structure that gets BP today, built from a list
  # of DayAdvance objects.
  def self.from_advances(advances)
    advances.select { |a| a.construction_output > 0 }
            .group_by { |a| a.fleet.construction_target }
            .map { |structure, list| new(structure, list) }
  end

  def initialize(structure, advances)
    @structure = structure
    @advances = advances
    @output = advances.sum(&:construction_output)
    total = structure.build_progress + output
    @build_progress = [total, structure.build_total].min
    @surplus = [total - structure.build_total, 0].max
  end

  def completes?
    output > 0 && build_progress >= structure.build_total
  end

  def upgrade?
    structure.data.key?("upgrading_to")
  end

  # The level the structure will have once an upgrade completes.
  def new_level
    structure.data["upgrading_to"]
  end
end
