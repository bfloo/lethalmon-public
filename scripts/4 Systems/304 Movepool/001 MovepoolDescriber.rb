# Module describing the moves a creature form can learn
module MovepoolDescriber
  # ID of the text file
  TEXT_FILE = 150_001

  # List of categories with the method telling if a learnable move belongs to them
  CATEGORY_PREDICATES = {
    level: :level_learnable?,
    tutor: :tutor_learnable?,
    tech: :tech_learnable?,
    breed: :breed_learnable?,
    evolution: :evolution_learnable?
  }.freeze
  # List of categories in display order
  CATEGORIES = CATEGORY_PREDICATES.keys.freeze
  # List of categories showing a level or an item name
  LABELLED_CATEGORIES = %i[level tech].freeze

  # --- Text IDs ---
  PAGE_LABEL = 0
  CATEGORY_TEXT_IDS = { level: 1, tutor: 2, tech: 3, breed: 4, evolution: 5 }.freeze
  EMPTY = 6
  HINT_MOVEPOOL = 7
  CATEGORY_PROMPT = 8
  ELLIPSIS = 9
  CATEGORY_BUTTON = 10
  LIST_CURSOR = 11
  VIEW_TITLE = 12

  # Sort rank of the tech items by db_symbol prefix
  TECH_PREFIX_RANKS = { 'tm' => 0, 'tr' => 1, 'hm' => 2 }.freeze
  # Sort rank of the tech items with another prefix
  UNKNOWN_TECH_RANK = 3
  # Sort key of the tech moves without item
  NO_ITEM_KEY = [UNKNOWN_TECH_RANK + 1, 0].freeze

  # Accented letters replaced for the alphabetical sort
  SORT_ACCENTED = 'ÀÁÂÄÃÇÈÉÊËÌÍÎÏÑÒÓÔÖÕÙÚÛÜÝàáâäãçèéêëìíîïñòóôöõùúûüýÿ'
  SORT_PLAIN = 'AAAAACEEEEIIIINOOOOOUUUUYaaaaaceeeeiiiinooooouuuuyy'

  # Move shown in a list
  # @!attribute db_symbol [Symbol] db_symbol of the move
  # @!attribute name [String] name of the move
  # @!attribute type [Integer] ID of the move type
  # @!attribute label [String] level or tech item name
  Entry = Struct.new(:db_symbol, :name, :type, :label)

  class << self
    # Get the moves of a form by category
    # @param db_symbol [Symbol] db_symbol of the creature
    # @param form [Integer]
    # @return [Hash{Symbol => Array<Entry>}]
    def entries_for(db_symbol, form)
      move_set = data_creature_form(db_symbol, form)&.move_set || []
      return CATEGORY_PREDICATES.to_h { |category, predicate| [category, build_category(category, move_set.select(&predicate))] }
    end

    # Get the name of a category
    # @param category [Symbol]
    # @return [String]
    def category_name(category)
      return text(CATEGORY_TEXT_IDS[category])
    end

    # Tell if a category shows a level or an item name
    # @param category [Symbol]
    # @return [Boolean]
    def labelled?(category)
      return LABELLED_CATEGORIES.include?(category)
    end

    # Get a text of the text file
    # @param text_id [Integer]
    # @return [String]
    def text(text_id)
      return ext_text(TEXT_FILE, text_id).to_s
    end

    private

    # Build the entries of a category
    # @param category [Symbol]
    # @param learnable_moves [Array<Studio::LearnableMove>]
    # @return [Array<Entry>]
    def build_category(category, learnable_moves)
      case category
      when :level then level_entries(learnable_moves)
      when :tech then tech_entries(learnable_moves)
      else alphabetical_entries(learnable_moves)
      end
    end

    # Build the level entries, sorted by level
    # @param learnable_moves [Array<Studio::LevelLearnableMove>]
    # @return [Array<Entry>]
    def level_entries(learnable_moves)
      ordered = learnable_moves.each_with_index.sort_by { |move, index| [move.level, index] }.map(&:first)
      ordered = ordered.uniq { |move| [move.move, move.level] }
      return ordered.filter_map { |move| build_entry(move.move, move.level.to_s) }
    end

    # Build the tech entries, sorted by item (moves without item last)
    # @param learnable_moves [Array<Studio::TechLearnableMove>]
    # @return [Array<Entry>]
    def tech_entries(learnable_moves)
      entries = learnable_moves.map(&:move).uniq.filter_map do |db_symbol|
        item, key = tech_items_by_move[db_symbol]
        entry = build_entry(db_symbol, item ? item.name.to_s : '')
        entry && [key || NO_ITEM_KEY + [sort_name(entry.name)], entry]
      end
      return entries.sort_by(&:first).map(&:last)
    end

    # Build the entries sorted by name
    # @param learnable_moves [Array<Studio::LearnableMove>]
    # @return [Array<Entry>]
    def alphabetical_entries(learnable_moves)
      entries = learnable_moves.map(&:move).uniq.filter_map { |db_symbol| build_entry(db_symbol, '') }
      return entries.sort_by { |entry| sort_name(entry.name) }
    end

    # Build an entry
    # @param db_symbol [Symbol]
    # @param label [String]
    # @return [Entry, nil] nil if the move does not exist
    def build_entry(db_symbol, label)
      move = data_move(db_symbol)
      return nil if move.nil? || move.db_symbol == :__undef__

      return Entry.new(db_symbol, move.name.to_s, data_type(move.type).id, label)
    end

    # Get the sort key of a tech item
    # @param item [Studio::TechItem]
    # @return [Array(Integer, Integer)]
    def tech_sort_key(item)
      prefix, number = item.db_symbol.to_s.match(/\A([a-z]+)(\d+)\z/)&.captures
      return [TECH_PREFIX_RANKS.fetch(prefix, UNKNOWN_TECH_RANK), number.to_i]
    end

    # Get the first tech item teaching each move, with its sort key
    # @return [Hash{Symbol => Array(Studio::TechItem, Array)}]
    def tech_items_by_move
      @tech_items_by_move ||= begin
        items = each_data_item.select { |item| item.is_a?(Studio::TechItem) }.map { |item| [item, tech_sort_key(item)] }
        items.sort_by(&:last).each_with_object({}) { |pair, hash| hash[pair.first.move] ||= pair }
      end
    end

    # Get the name used by the alphabetical sort
    # @param name [String]
    # @return [String]
    def sort_name(name)
      return name.tr(SORT_ACCENTED, SORT_PLAIN).downcase
    end
  end
end
