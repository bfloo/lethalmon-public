# Module that turns Studio evolution data into player readable text
# @note Conditions are never reimplemented: PFM::Pokemon.evolution_criteria is replayed
#   so the screen cannot diverge from what evolve_check actually does
module EvolutionDescriber
  # ID of the text file (Data/Text/Dialogs/150000.csv)
  TEXT_FILE = 150_000

  # Fallback list of the conditions describing a player action instead of a creature
  # state, used when the engine registry cannot be read
  # @note stone is an exception at display time, it is resolved against the bag (see Entry#bag_check)
  DEFAULT_ACTION_CONDITIONS = %i[stone trade tradeWith].freeze

  # Condition carried by Mega Stones, never a real evolution
  MEGA_CONDITION = :gemme

  # Sentence template by condition combination (types sorted, joined by +)
  SENTENCE_IDS = {
    'minLevel' => 10,
    'stone' => 11,
    'minLoyalty' => 12,
    'gender+minLevel' => 13,
    'skill1' => 14,
    'func+minLevel' => 15,
    'itemHold+minLevel' => 16,
    'trade' => 17,
    'func' => 18,
    'minLevel+stone' => 19,
    'gender+stone' => 20,
    'maps+stone' => 21,
    'dayNight+minLoyalty' => 22,
    'gemme' => 23
  }.freeze

  # Description of the code conditions, by method name
  FUNC_TEXT_IDS = {
    elv_kicklee: 40,
    elv_tygnon: 41,
    elv_kapoera: 42,
    elv_armulys: 43,
    elv_blindalys: 44,
    elv_demanta: 45,
    elv_pandarbare: 46,
    elv_carabing: 47,
    elv_escargaume: 48,
    elv_toxtricity_amped: 49,
    elv_toxtricity_low_key: 50
  }.freeze

  # Labels of the $game_variables[Yuki::Var::TJN_Tone] values (0 = night, 3 = day)
  MOMENT_TEXT_IDS = { 0 => 32, 1 => 33, 2 => 34, 3 => 35 }.freeze

  # Gender labels, indexed like PFM::Pokemon#gender (1 = male, 2 = female)
  GENDER_TEXT_IDS = { 1 => 30, 2 => 31 }.freeze

  # Condition state marks
  # @note PokemonDS has neither ✓ nor ✗, and ○ looked like the letter O
  MARK_MET = 27
  MARK_UNMET = 28
  MARK_ACTION = 29
  MARK_TEXT_IDS = { met: MARK_MET, unmet: MARK_UNMET, action: MARK_ACTION }.freeze

  # --- Fixed text IDs ---
  TITLE = 0
  NO_EVOLUTION = 1
  UNKNOWN_VALUE = 4
  LEVEL_PROGRESS = 5
  LOYALTY_PROGRESS = 6
  HELD_ITEM = 7
  NO_HELD_ITEM = 8
  IN_BAG = 9
  NOT_IN_BAG = 24
  UNKNOWN_SENTENCE = 25
  FORM_NUMBER = 26
  SHORT_LEVEL = 60
  SHORT_LOYALTY = 61
  SHORT_TRADE = 62
  SHORT_FUNC = 63
  STATUS_MET = 70
  STATUS_UNMET = 71
  HINT_EVOLUTIONS = 72
  HINT_INFO = 73
  LIST_CURSOR = 74

  # Priority order of the compact list label, what the player can act on first
  SHORT_LABEL_PRIORITY = %i[stone itemHold minLevel skill1 minLoyalty trade func].freeze

  class << self
    # Get the evolutions of a form, Mega Evolutions excluded
    # @param source [PFM::Pokemon, Symbol] the creature being viewed, or a species
    # @param form [Integer] ignored when source is a PFM::Pokemon
    # @return [Array<Entry>]
    def entries_for(source, form = 0)
      db_symbol, form = resolve_target(source, form)
      evolutions = form_evolutions(db_symbol, form)
      return [] if evolutions.empty?

      pokemon = source.is_a?(Symbol) ? nil : source
      entries = evolutions.map { |evolution| Entry.new(evolution, db_symbol, pokemon) }
      return disambiguate(entries)
    end

    # Tell if a form evolves, without building any entry
    # @note used by the page availability test, which runs on every page and creature change
    # @param source [PFM::Pokemon, Symbol]
    # @param form [Integer]
    # @return [Boolean]
    def evolves?(source, form = 0)
      db_symbol, form = resolve_target(source, form)
      return !form_evolutions(db_symbol, form).empty?
    end

    # Get the conditions describing a player action instead of a creature state
    # @note derived from the engine registry, so a criteria added later is covered
    # @return [Array<Symbol>]
    def action_conditions
      @action_conditions ||= begin
        derived = PFM::Pokemon.evolution_reason_required_criteria.values.flatten.uniq
        derived.empty? ? DEFAULT_ACTION_CONDITIONS : derived
      rescue StandardError
        DEFAULT_ACTION_CONDITIONS
      end
    end

    # Get a text of the feature text file
    # @param text_id [Integer]
    # @return [String]
    def text(text_id)
      return ext_text(TEXT_FILE, text_id).to_s
    end

    # Get a formated text, falling back to the raw template on a missing key
    # @param text_id [Integer]
    # @param values [Hash]
    # @return [String]
    def format_text(text_id, **values)
      template = text(text_id)
      return format(template, **values)
    rescue StandardError
      return template.to_s
    end

    private

    # Get the real evolutions of a form, Mega Evolutions excluded
    # @param db_symbol [Symbol]
    # @param form [Integer]
    # @return [Array<Studio::CreatureForm::Evolution>]
    def form_evolutions(db_symbol, form)
      creature_form = data_creature_form(db_symbol, form)
      return [] unless creature_form

      return (creature_form.evolutions || []).reject do |evolution|
        evolution.conditions.any? { |condition| condition[:type] == MEGA_CONDITION }
      end
    end

    # Tell apart the branches nothing could separate on screen
    # @note forms share their 100067.csv label but not their icon, so the form number
    #   is only needed when name and icon both collide (no such case in current data)
    # @param entries [Array<Entry>]
    # @return [Array<Entry>]
    def disambiguate(entries)
      entries.group_by { |entry| [entry.name, entry.icon_filename] }.each_value do |group|
        next if group.size < 2
        next if group.map(&:form).uniq.size < 2

        group.each(&:disambiguate_by_form!)
      end
      return entries
    end

    # Reduce a heterogeneous source to a species / form pair
    # @param source [PFM::Pokemon, Symbol]
    # @param form [Integer]
    # @return [Array(Symbol, Integer)]
    def resolve_target(source, form)
      return [source, form] if source.is_a?(Symbol)

      return [source.db_symbol, source.form]
    end
  end

  # State of a condition for the creature being viewed
  # @!attribute type [Symbol] Studio condition type
  # @!attribute status [Symbol] :met, :unmet, :action or :unknown
  # @!attribute text [String] numeric complement, empty when there is none
  Check = Struct.new(:type, :status, :text)

  # Data class describing a possible evolution, ready to be displayed
  class Entry
    # @return [Symbol] targeted species
    attr_reader :db_symbol
    # @return [Integer] targeted form
    attr_reader :form
    # @return [PFM::Pokemon, nil] creature being viewed, nil outside the Summary
    attr_reader :pokemon

    # Create a new evolution entry
    # @param evolution [Studio::CreatureForm::Evolution]
    # @param source_db_symbol [Symbol] species to fall back on when the evolution targets none
    # @param pokemon [PFM::Pokemon, nil]
    def initialize(evolution, source_db_symbol, pokemon)
      @evolution = evolution
      @db_symbol = evolution.db_symbol || source_db_symbol
      @form = evolution.form || 0
      @pokemon = pokemon
    end

    # Get the Studio form targeted by the evolution
    # @return [Studio::CreatureForm]
    def target_form
      @target_form ||= data_creature_form(@db_symbol, @form)
    end

    # Get the displayed name, suffixed with the form name when it is not form 0
    # @return [String]
    def name
      @name ||= build_name
    end

    # Force the form number as a marker, for want of a distinct form name
    # @note called by EvolutionDescriber.disambiguate, never directly
    def disambiguate_by_form!
      @fallback_suffix = EvolutionDescriber.format_text(FORM_NUMBER, form: @form)
      @name = nil
    end

    # Get the targeted form name, empty for form 0 or missing data
    # @return [String]
    def form_name
      return '' if @form == 0

      return target_form.form_name.to_s
    rescue StandardError
      return ''
    end

    # Get the gender used to represent the target
    # @note a gender condition imposes its own, otherwise the female rate decides, so
    #   that the icon stays deterministic instead of being rolled
    # @return [Integer] 1 = male, 2 = female
    def display_gender
      @display_gender ||= begin
        constrained = condition_value(:gender)
        constrained ? constrained.to_i : (target_form.female_rate == 100 ? 2 : 1)
      end
    end

    # Get the icon filename actually shown for the target, in graphics/pokedex/pokeicon
    # @note some forms only differ by their female slot (Basculegion 0902_01, Hisuian
    #   Lilligant 0549_01), hence the gender given to the engine resolution
    # @return [String]
    def icon_filename
      @icon_filename ||= PFM::Pokemon.icon_filename(@db_symbol, @form, display_gender == 2, false, false).to_s
    rescue StandardError
      return ''
    end

    # Get the display creature feeding UI::PokemonIconSprite
    # @return [PFM::Pokemon]
    def display_creature
      @display_creature ||= PFM::Pokemon.generate_from_hash(
        id: @db_symbol, level: 1, no_shiny: true, form: @form, gender: display_gender
      )
    end

    # Get the item bound to the evolution (stone, held item or Mega Stone)
    # @return [Symbol, nil]
    def item_db_symbol
      value = condition_value(:stone) || condition_value(:itemHold) || condition_value(MEGA_CONDITION)
      return value&.to_sym
    end

    # Get the full sentence describing the evolution method
    # @return [String]
    def sentence
      @sentence ||= EvolutionDescriber.format_text(sentence_text_id, **sentence_values)
    end

    # Get the compact label shown in the list
    # @return [String]
    def short_label
      return @short_label if @short_label

      type = SHORT_LABEL_PRIORITY.find { |candidate| condition_value(candidate) }
      return @short_label = '' unless type

      return @short_label = short_label_for(type)
    end

    # Get the state of each condition, for the detail panel
    # @return [Array<Check>]
    def checks
      @checks ||= conditions.map { |condition| check_for(condition) }
    end

    # Get the overall verdict, empty on a neutral lookup (Pokedex)
    # @return [String]
    def status_line
      return '' unless @pokemon

      return EvolutionDescriber.text(ready? ? STATUS_MET : STATUS_UNMET)
    end

    # Tell if everything checkable is fulfilled
    # @return [Boolean]
    def ready?
      return checks.none? { |check| check.status == :unmet }
    end

    private

    # @return [Array<Hash>] raw Studio conditions
    def conditions
      return @evolution.conditions || []
    end

    # Build the species name, completed by a useful form marker
    # @return [String]
    def build_name
      base = data_creature(@db_symbol).name
      suffix = form_name
      suffix = @fallback_suffix.to_s if suffix.empty? || suffix == base
      return base if suffix.empty?

      return "#{base} (#{suffix})"
    end

    # Get the ID of the sentence template
    # @note an unlisted combination, or a code condition without a description, falls
    #   back to the generic sentence rather than rendering a hole
    # @return [Integer]
    def sentence_text_id
      text_id = SENTENCE_IDS[condition_key]
      return UNKNOWN_SENTENCE unless text_id
      return UNKNOWN_SENTENCE if condition_value(:func) && func_text.empty?

      return text_id
    end

    # Get the template key: condition types sorted and joined
    # @return [String]
    def condition_key
      return @condition_key ||= conditions.map { |condition| condition[:type].to_s }.sort.join('+')
    end

    # Get the value of a condition, nil when absent
    # @param type [Symbol]
    # @return [Object, nil]
    def condition_value(type)
      return @evolution.condition_data(type)
    end

    # Get every interpolable value of the template
    # @note all keys are always provided so a translated template referencing an
    #   unexpected one stays harmless
    # @return [Hash]
    def sentence_values
      return {
        level: condition_value(:minLevel).to_i,
        loyalty: condition_value(:minLoyalty).to_i,
        item: item_name,
        move: move_name,
        gender: gender_text,
        moment: moment_text,
        extra: func_text,
        place: place_text
      }
    end

    # @return [String]
    def item_name
      db_symbol = item_db_symbol
      return '' unless db_symbol

      return data_item(db_symbol).name.to_s
    end

    # @return [String]
    def move_name
      value = condition_value(:skill1)
      return '' unless value

      return data_move(value.to_sym).name.to_s
    end

    # @return [String]
    def gender_text
      text_id = GENDER_TEXT_IDS[condition_value(:gender).to_i]
      return text_id ? EvolutionDescriber.text(text_id) : ''
    end

    # @return [String]
    def moment_text
      text_id = MOMENT_TEXT_IDS[condition_value(:dayNight)]
      return text_id ? EvolutionDescriber.text(text_id) : ''
    end

    # @return [String]
    def func_text
      value = condition_value(:func)
      return '' unless value

      text_id = FUNC_TEXT_IDS[value.to_sym]
      return text_id ? EvolutionDescriber.text(text_id) : ''
    end

    # Get the zone names covering the maps listed by the maps condition
    # @return [String]
    def place_text
      map_ids = condition_value(:maps)
      return '' unless map_ids

      names = Array(map_ids).map { |map_id| zone_name(map_id) }.compact.uniq
      return names.empty? ? EvolutionDescriber.text(UNKNOWN_VALUE) : names.join(', ')
    end

    # @param map_id [Integer]
    # @return [String, nil]
    def zone_name(map_id)
      zone = each_data_zone.find { |candidate| candidate.maps.include?(map_id) }
      return zone&.name
    end

    # Get the compact label for a given condition type
    # @param type [Symbol]
    # @return [String]
    def short_label_for(type)
      case type
      when :stone, :itemHold then item_name
      when :minLevel then EvolutionDescriber.format_text(SHORT_LEVEL, level: condition_value(:minLevel).to_i)
      when :skill1 then move_name
      when :minLoyalty then EvolutionDescriber.text(SHORT_LOYALTY)
      when :trade then EvolutionDescriber.text(SHORT_TRADE)
      when :func then EvolutionDescriber.text(SHORT_FUNC)
      else ''
      end
    end

    # Get the state of a condition for the creature being viewed
    # @param condition [Hash]
    # @return [Check]
    def check_for(condition)
      type = condition[:type]
      return bag_check(condition) if type == :stone
      return Check.new(type, :action, '') if EvolutionDescriber.action_conditions.include?(type)
      return Check.new(type, :unknown, '') unless @pokemon

      status = evaluate(condition) ? :met : :unmet
      return Check.new(type, status, state_detail(condition))
    end

    # Get the state of a stone condition, resolved against the bag
    # @note the engine criteria requires an evolution context and would always answer false
    # @param condition [Hash]
    # @return [Check]
    def bag_check(condition)
      return Check.new(:stone, :action, '') unless @pokemon && $bag

      quantity = $bag.item_quantity(condition[:value].to_sym)
      return Check.new(:stone, :unmet, EvolutionDescriber.text(NOT_IN_BAG)) unless quantity.positive?

      return Check.new(:stone, :met, EvolutionDescriber.format_text(IN_BAG, count: quantity))
    rescue StandardError
      return Check.new(:stone, :action, '')
    end

    # Replay the engine criteria on the creature being viewed
    # @param condition [Hash]
    # @return [Boolean]
    def evaluate(condition)
      block = PFM::Pokemon.evolution_criteria[condition[:type]]
      return false unless block

      return @pokemon.instance_exec(condition[:value], nil, :level_up, &block) ? true : false
    rescue StandardError
      return false
    end

    # Get the numeric complement shown for a checkable condition
    # @param condition [Hash]
    # @return [String]
    def state_detail(condition)
      case condition[:type]
      when :minLevel
        EvolutionDescriber.format_text(LEVEL_PROGRESS, current: @pokemon.level, required: condition[:value].to_i)
      when :minLoyalty
        EvolutionDescriber.format_text(LOYALTY_PROGRESS, current: @pokemon.loyalty, required: condition[:value].to_i)
      when :itemHold
        held_item_detail
      else
        ''
      end
    end

    # Get the complement shown for the held item condition
    # @return [String]
    def held_item_detail
      db_symbol = @pokemon.item_db_symbol
      return EvolutionDescriber.text(NO_HELD_ITEM) if db_symbol.nil? || db_symbol == :__undef__

      return EvolutionDescriber.format_text(HELD_ITEM, item: data_item(db_symbol).name)
    end
  end
end
