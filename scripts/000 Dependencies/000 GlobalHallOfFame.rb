require 'time'

# Module handling the Hall of Fame data shared across save files (outside of any single save).
# Mirrors the PokedexGlobal pattern, with one key difference: the Pokedex is a set of
# counters that only grows (clear + reimport is safe), while the Hall of Fame is a log of
# unique victory events, so it must be merged by union/deduplication instead of overwritten.
module GlobalHallOfFame
  module_function

  XOR_KEY = 0x13371337
  DATE_FORMAT = '%Y-%m-%dT%H:%M:%S%z'
  # Canonical difficulty keys (see #difficulty_mode) and their Data/Text/Dialogs/100025.csv label id
  # (text_get(25, id)), translated at display time
  DIFFICULTY_TEXT_IDS = { classic: 23, discovery: 27, speedrun: 45, hardcore: 46, randomizer: 47 }.freeze
  # Any other string found in game_mod is legacy pre-translated text (victories registered before
  # these keys existed) and is kept as-is instead of being symbolized.
  DIFFICULTY_KEYS = DIFFICULTY_TEXT_IDS.keys.map(&:to_s).freeze

  # Language-independent difficulty of a game, from its switches and variables
  # @param switches [Game_Switches, nil]
  # @param variables [Game_Variables]
  # @return [Symbol] a key of DIFFICULTY_TEXT_IDS
  def difficulty_mode(switches, variables)
    return :speedrun if switches&.[](Yuki::Sw::SPEEDRUN_MODE) == true
    return :hardcore if switches&.[](Yuki::Sw::HARDCORE_MODE) == true
    return :randomizer if switches&.[](Yuki::Sw::RANDOMIZER_MODE) == true

    return variables[113] == 6 ? :discovery : :classic
  end

  # @param mode [Symbol] a key of DIFFICULTY_TEXT_IDS
  # @return [String] the translated difficulty label
  def difficulty_text(mode)
    return text_get(25, DIFFICULTY_TEXT_IDS[mode])
  end

  # Returns the full path to the Global Hall of Fame data file
  # @return [String]
  def hall_of_fame_data_file_path
    return File.join(GamePlay::Save.save_root_path, 'GlobalHallOfFame.dat')
  end

  # Merges the current save's victories into the global file and writes it to disk.
  # Called before every save, regardless of speedrun mode (unlike the Pokedex Global,
  # every victory including speedrun ones is kept in the shared history).
  def update_global_hall_of_fame_info
    local_victories = PFM.game_state.hall_of_fame&.player_victory || []
    return if local_victories.empty?

    backfill_missing_uids(local_victories)

    incoming = local_victories.map { |victory| victory_to_light_hash(victory) }
    write_global_victories(merge_by_uid(load_global_victories, incoming))
    log_info('Hall of Fame Global sauvegardé avec succès.')
  rescue StandardError => e
    log_error("Hall of Fame Global : échec de la sauvegarde (#{e.message})")
  end

  # Merges the victories of another global file into the current one.
  # @param source [String] path of the file to absorb
  def absorb_file(source)
    incoming = load_global_victories(source)
    return if incoming.empty?

    write_global_victories(merge_by_uid(load_global_victories, incoming))
  end

  # @param victories [Array<Hash>] the light victory hashes to store in the global file
  def write_global_victories(victories)
    json_data = { version: 1, victories: victories }.to_json
    EncryptedDataFile.save_encrypted(hall_of_fame_data_file_path, json_data, XOR_KEY)
  end

  # Builds the combined list of victories (local + global) used for display purposes.
  # Never mutates local_victories nor the active save's Hall of Fame data.
  # @param local_victories [Array<Hash>] the current save's PFM::Hall_of_Fame#player_victory
  # @return [Array<Hash>]
  def merged_history(local_victories)
    local_uids = local_victories.map { |victory| victory[:uid] }.compact
    global_only = load_global_victories.reject { |hash| local_uids.include?(hash['uid']) }
    reconstructed = global_only.map { |hash| light_hash_to_victory(hash) }.compact

    return local_victories + reconstructed
  end

  # Assigns a stable uid to victories registered before this field existed (legacy saves).
  # Mutates player_victory IN PLACE so the generated uid gets persisted into the local save
  # on this very GamePlay::Save.save call, instead of being regenerated (and colliding) on
  # every subsequent save.
  # @param local_victories [Array<Hash>]
  def backfill_missing_uids(local_victories)
    local_victories.each do |victory|
      next if victory[:uid] && !victory[:uid].to_s.empty?

      entry_date = victory[:entry_date].respond_to?(:to_i) ? victory[:entry_date].to_i : Time.new.to_i
      victory[:uid] = "legacy-#{$trainer&.id || 0}-#{entry_date}-#{rand(1_000_000)}"
    end
  end

  # --- Loading ---

  # @param path [String] global file to read
  # @return [Array<Hash>] the light victory hashes stored in that file
  def load_global_victories(path = hall_of_fame_data_file_path)
    return [] unless File.exist?(path)

    json_data = EncryptedDataFile.load_encrypted(path, XOR_KEY)
    return [] unless json_data

    return Array(JSON.parse(json_data)['victories'])
  rescue StandardError => e
    log_error("Hall of Fame Global : fichier corrompu ou illisible (#{e.message})")
    return []
  end

  # Unions two arrays of light victory hashes, deduplicated by uid (last write wins)
  # @param existing [Array<Hash>]
  # @param incoming [Array<Hash>]
  # @return [Array<Hash>]
  def merge_by_uid(existing, incoming)
    by_uid = {}
    existing.each { |hash| by_uid[hash['uid']] = hash unless hash['uid'].to_s.empty? }
    incoming.each { |hash| by_uid[hash['uid']] = hash unless hash['uid'].to_s.empty? }
    return by_uid.values
  end

  # --- Victory <-> light hash ---

  # @param victory [Hash] a PFM::Hall_of_Fame victory entry (rich, holds real PFM::Pokemon)
  # @return [Hash] JSON-safe light representation
  def victory_to_light_hash(victory)
    return {
      'uid' => victory[:uid].to_s,
      'mode' => victory[:mode].to_s,
      'trainer_name' => victory[:trainer_name].to_s,
      'play_time' => victory[:play_time].to_s,
      'entry_date' => format_entry_date(victory[:entry_date]),
      'game_mod' => victory[:game_mod].to_s,
      'trainer_battler' => victory[:trainer_battler].to_s,
      'team' => Array(victory[:team]).filter_map { |pokemon| pokemon_to_light_hash(pokemon) }
    }
  end

  # @param hash [Hash] a light victory hash coming from the global file
  # @return [Hash, nil] a display-ready victory entry (team rebuilt as real PFM::Pokemon)
  def light_hash_to_victory(hash)
    return nil unless hash.is_a?(Hash)

    return {
      uid: hash['uid'],
      mode: (hash['mode'] || 'league').to_sym,
      trainer_name: hash['trainer_name'],
      play_time: hash['play_time'],
      entry_date: parse_entry_date(hash['entry_date']),
      game_mod: normalize_game_mod(hash['game_mod']),
      trainer_battler: hash['trainer_battler'],
      team: Array(hash['team']).filter_map { |pokemon_hash| light_hash_to_pokemon(pokemon_hash) }
    }
  end

  # Turns a canonical difficulty key back into a Symbol after a JSON round-trip.
  # Legacy pre-translated strings (not a known key) are returned untouched.
  # @param value [String, nil]
  # @return [Symbol, String, nil]
  def normalize_game_mod(value)
    return value.to_sym if value.is_a?(String) && DIFFICULTY_KEYS.include?(value)

    return value
  end

  def format_entry_date(entry_date)
    return nil unless entry_date.respond_to?(:strftime)

    return entry_date.strftime(DATE_FORMAT)
  end

  def parse_entry_date(str)
    return nil unless str.is_a?(String)

    return Time.strptime(str, DATE_FORMAT)
  rescue ArgumentError, TypeError
    return nil
  end

  # @param pokemon [PFM::Pokemon]
  # @return [Hash, nil]
  def pokemon_to_light_hash(pokemon)
    return nil unless pokemon

    return {
      'db_symbol' => pokemon.db_symbol.to_s,
      'level' => pokemon.level,
      'shiny' => pokemon.shiny?,
      'form' => pokemon.form,
      'gender' => pokemon.gender,
      'given_name' => pokemon.given_name
    }
  rescue StandardError => e
    log_error("Hall of Fame Global : échec de l'export d'un Pokémon (#{e.message})")
    return nil
  end

  # @param hash [Hash]
  # @return [PFM::Pokemon, nil]
  def light_hash_to_pokemon(hash)
    return nil unless hash.is_a?(Hash) && hash['db_symbol']

    db_symbol = hash['db_symbol'].to_sym
    level = (hash['level'] || 1).to_i.clamp(1, 9999)
    shiny = hash['shiny'] == true
    form = (hash['form'] || -1).to_i

    return PFM::Pokemon.new(db_symbol, level, shiny, !shiny, form, gender: hash['gender'], given_name: hash['given_name'])
  rescue StandardError => e
    log_error("Hall of Fame Global : échec de la reconstruction d'un Pokémon (#{e.message})")
    return nil
  end
end
