module Dungeon
  module_function

  # Initializes the dungeon IDs in the global state.
  # Copies the dungeon metadata from META[:DUNGEON_META] into $lethalmon_state[:dungeon_ids].
  #
  # @return [void]
  def init_dungeon_ids
    $lethalmon_state[:dungeon_ids] = META[:DUNGEON_META].map(&:dup)
    force_repeatable if $game_switches[134]
  end

  # Sets the :repeatable flag to true only for dungeons that are not yet repeatable.
  #
  # @return [void]
  def force_repeatable_new
    $lethalmon_state[:dungeon_ids].each { |d| d[:repeatable] = true unless d[:repeatable] }
  end

  # Sets the :repeatable flag to true for all dungeon IDs in the global $lethalmon_state.
  #
  # Iterates through each dungeon hash in the $lethalmon_state[:dungeon_ids] array
  # and sets the :repeatable key to true, making all dungeons repeatable.
  #
  # @return [void]
  def force_repeatable
    $lethalmon_state[:dungeon_ids].each { |d| d[:repeatable] = true }
  end

  # Retrieves a dungeon object from the global state by its unique ID.
  #
  # @param id [Integer, String] The unique identifier of the dungeon to find.
  # @return [Hash, nil] The dungeon hash if found, or nil if no dungeon with the given ID exists.
  def get_by_id(id)
    $lethalmon_state[:dungeon_ids].find { |d| d[:id] == id }
  end

  # Retrieves played dungeon
  def get_played_dungeon
    counted_dungeon = []
    $lethalmon_state[:dungeon_ids].each do |d|
      counted_dungeon << d if d[:count] != 0
    end
    return counted_dungeon
  end

  # Retrieves a dungeon hash from the global $lethalmon_state by its name.
  #
  # @param name [String] The name of the dungeon to find.
  # @return [Hash, nil] The dungeon hash if found, otherwise nil.
  def get_by_name(name)
    $lethalmon_state[:dungeon_ids].find { |d| d[:name] == name }
  end

  # Name of a dungeon shown on screen, in the current language. The :name of the dungeon hashes is
  # also their key (get_by_name, saves): it never changes, only its display does.
  # Data/Text/Dialogs/150006.csv: line N-1 = planet N (the code itself, a name in Chinese).
  #
  # @param dungeon [Hash, String, nil] dungeon hash or its :name
  # @return [String]
  def display_name(dungeon)
    name = (dungeon.is_a?(Hash) ? dungeon[:name] : dungeon).to_s
    number = name[/\A\d+/]
    return name unless number

    text = Studio::Text.get_external(150_006, number.to_i - 1)
    text.nil? || text.empty? || text.start_with?('[') ? name : text
  end

  # Retrieves all dungeon IDs associated with a specific biome.
  #
  # @param biome [String, Symbol] The biome to filter dungeons by.
  # @return [Array<Hash>] An array of dungeon hashes that include the specified biome.
  def get_by_biome(biome)
    $lethalmon_state[:dungeon_ids].select { |d| d[:biomes].include?(biome) }
  end

  # Returns a list of dungeon hashes whose :biomes key contains at least one biome from the given biome_list.
  #
  # @param biome_list [Array] An array of biome identifiers to match against each dungeon's :biomes.
  # @return [Array<Hash>] An array of dungeon hashes that have at least one matching biome.
  def get_by_biomes(biome_list)
    $lethalmon_state[:dungeon_ids].select do |d|
      d[:biomes] && (d[:biomes] & biome_list).any?
    end
  end

  # Selects a random dungeon from the available list, optionally filtered by biome.
  #
  # @param biome [Symbol, String, nil] The biome to filter dungeons by. If nil, uses all dungeons.
  # @param choose [Boolean] If true, sets a game switch indicating a dungeon was chosen.
  # @param auto_increment [Boolean] If true, increments the dungeon count and updates game variables.
  # @return [Hash, nil] The selected dungeon hash, or nil if no suitable dungeon is found.
  def get_random(biome = nil, choose: false, auto_increment: true)
    dungeons = biome ? get_by_biome(biome) : $lethalmon_state[:dungeon_ids]
    puts "are duingeons empty ? #{dungeons.empty?}"
    return nil if dungeons.empty?

    dungeon_filtered = dungeons.select { |d| d[:repeatable] || (d[:count] < 1 && !d[:repeatable]) }
    return nil if dungeon_filtered.empty?

    dungeon = dungeon_filtered.sample
    p dungeon
    if auto_increment
      $game_variables[999] = dungeon[:id]
      $game_switches[941] = true if choose
      increment_count
    end

    p dungeon
    dungeon
  end

  # Increments the count for the current dungeon.
  #
  # Finds the dungeon in the global state `$lethalmon_state[:dungeon_ids]` whose `:id`
  # matches the value of `$game_variables[999]`. If such a dungeon is found,
  # increments its `:count` by 1.
  #
  # Does nothing if no matching dungeon is found.
  def increment_count
    dungeon = $lethalmon_state[:dungeon_ids].find { |d| d[:id] == $game_variables[999] }
    return unless dungeon

    dungeon[:count] = dungeon[:count].to_i + 1
  end

  # Synchronizes the current dungeon state with the dungeon metadata.
  #
  # This method updates `$lethalmon_state[:dungeon_ids]` by mapping over `META[:DUNGEON_META]`.
  # For each dungeon in the metadata, it checks if a corresponding dungeon exists in the current state.
  # If it exists, it merges the `:count` attribute from the current state into the metadata.
  # If it does not exist, it duplicates the metadata entry.
  #
  # This ensures that the dungeon state remains consistent with the metadata,
  # while preserving the `:count` attribute for existing dungeons.
  def synchronize
    current_dungeons = $lethalmon_state[:dungeon_ids]
    current_by_id = current_dungeons.index_by { |d| d[:id] }

    $lethalmon_state[:dungeon_ids] = META[:DUNGEON_META].map do |meta|
      merged = meta.merge(count: current_by_id[meta[:id]]&.[](:count).to_i)
      $game_switches[134] ? merged.merge(repeatable: true) : merged
    end
  end
end
