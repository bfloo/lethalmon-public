module Dungeon
  module_function
  # Returns the list of available biomes from the META configuration.
  #
  # @return [Array] an array of biome identifiers defined in META[:BIOMES]
  def available_biomes
    META[:BIOMES]
  end
end
