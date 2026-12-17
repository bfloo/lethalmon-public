module PFM
  class Randomizer
    # Keep the build of a trainer's Pokemon (EVs, IVs, nature, item) on its randomized replacement, adapted to it:
    # - EVs, IVs and nature swap Attack and Sp. Atk when the replacement attacks on the other side
    # - an item made for the original Pokemon is converted (type of its best move, Choice item of its side…)
    module TrainerBuild
      # Type boosting items, by family and type
      PLATES = {
        fire: :flame_plate, water: :splash_plate, electric: :zap_plate, grass: :meadow_plate, ice: :icicle_plate,
        fighting: :fist_plate, poison: :toxic_plate, ground: :earth_plate, flying: :sky_plate, psychic: :mind_plate,
        bug: :insect_plate, rock: :stone_plate, ghost: :spooky_plate, dragon: :draco_plate, dark: :dread_plate,
        steel: :iron_plate, fairy: :pixie_plate
      }.freeze
      BOOSTERS = {
        normal: :silk_scarf, fire: :charcoal, water: :mystic_water, electric: :magnet, grass: :miracle_seed,
        ice: :never_melt_ice, fighting: :black_belt, poison: :poison_barb, ground: :soft_sand, flying: :sharp_beak,
        psychic: :twisted_spoon, bug: :silver_powder, rock: :hard_stone, ghost: :spell_tag, dragon: :dragon_fang,
        dark: :black_glasses, steel: :metal_coat, fairy: :fairy_feather
      }.freeze
      INCENSES = %i[sea_incense wave_incense rose_incense odd_incense rock_incense].freeze
      GEM_TYPES = %i[normal fire water electric grass ice fighting poison ground flying psychic bug rock ghost dragon dark
                     steel fairy].freeze

      # Items made for one species: [species that use it, replacement elsewhere]
      SPECIES_ITEMS = {
        light_ball: [%i[pikachu], :life_orb], thick_club: [%i[cubone marowak], :life_orb],
        leek: [%i[farfetch_d sirfetch_d], :scope_lens], stick: [%i[farfetch_d sirfetch_d], :scope_lens],
        lucky_punch: [%i[chansey], :scope_lens], deep_sea_tooth: [%i[clamperl], :life_orb],
        deep_sea_scale: [%i[clamperl], :leftovers], metal_powder: [%i[ditto], :leftovers], quick_powder: [%i[ditto], :life_orb],
        soul_dew: [%i[latias latios], :life_orb], adamant_orb: [%i[dialga], :life_orb], lustrous_orb: [%i[palkia], :life_orb],
        griseous_orb: [%i[giratina], :life_orb], rusted_sword: [%i[zacian], :life_orb], rusted_shield: [%i[zamazenta], :leftovers]
      }.freeze
      # Abilities that turn Flame Orb / Toxic Orb into an asset
      ORB_ABILITIES = {
        flame_orb: %i[guts quick_feet marvel_scale flare_boost magic_guard],
        toxic_orb: %i[guts quick_feet marvel_scale toxic_boost poison_heal magic_guard]
      }.freeze
      # Items meant to be given to the opponent (Trick) or for Trick Room
      TRICK_ITEMS = %i[lagging_tail iron_ball sticky_barb ring_target].freeze
      TRICK_MOVES = %i[trick switcheroo fling bestow trick_room].freeze

      module_function

      # Copy the build of the original Pokemon on its replacement
      # @param original [PFM::Pokemon] the Pokemon set in Studio
      # @param creature [PFM::Pokemon] its randomized replacement
      # @param keep_item [Boolean] false when the replacement already holds the item it needs (Mega Stone)
      # @return [PFM::Pokemon] the replacement
      def transfer(original, creature, keep_item: true)
        return creature if creature.equal?(original)

        swap = needs_swap?(original, creature)
        %w[hp atk dfe spd ats dfs].each do |stat|
          from = swap ? { 'atk' => 'ats', 'ats' => 'atk' }.fetch(stat, stat) : stat
          creature.send("ev_#{stat}=", original.send("ev_#{from}"))
          creature.send("iv_#{stat}=", original.send("iv_#{from}"))
        end
        creature.instance_variable_set(:@nature, swap ? swapped_nature(original.nature_id) : original.nature_id)
        creature.item_holding = data_item(adapt_item(original.item_db_symbol, creature)).id if keep_item
        creature.hp = creature.max_hp
        return creature
      end

      # Tell if the replacement attacks on the other side than the original build (physical / special)
      # @param original [PFM::Pokemon]
      # @param creature [PFM::Pokemon]
      # @return [Boolean]
      def needs_swap?(original, creature)
        built = build_side(original)
        side = attack_side(creature)
        return built && side && built != side
      end

      # Side of the original build: by its EVs, then by its nature
      # @param pokemon [PFM::Pokemon]
      # @return [Symbol, nil] :physical, :special or nil if neutral
      def build_side(pokemon)
        return pokemon.ev_atk > pokemon.ev_ats ? :physical : :special if pokemon.ev_atk != pokemon.ev_ats

        nature = data_nature(pokemon.nature_id)
        return nil if nature.atk == nature.ats

        return nature.atk > nature.ats ? :physical : :special
      end

      # Side the Pokemon attacks on: by its damaging moves, then by its base stats
      # @param pokemon [PFM::Pokemon]
      # @return [Symbol, nil] :physical, :special or nil if it has no damaging move
      def attack_side(pokemon)
        categories = pokemon.skills_set.map { |skill| skill.data.category }
        physical = categories.count(:physical)
        special = categories.count(:special)
        return nil if physical + special == 0
        return physical > special ? :physical : :special if physical != special

        return pokemon.base_atk >= pokemon.base_ats ? :physical : :special
      end

      # Nature with Attack and Sp. Atk modifiers swapped (Adamant → Modest, Jolly → Timid…)
      # @param nature_id [Integer]
      # @return [Integer]
      def swapped_nature(nature_id)
        stats = data_nature(nature_id).stats
        swapped = stats.merge(atk: stats[:ats], ats: stats[:atk])
        return each_data_nature.find { |nature| nature.stats == swapped }&.id || nature_id
      end

      # Item the replacement holds instead of the original one
      # @param item [Symbol] db_symbol of the original item
      # @param creature [PFM::Pokemon] the replacement (moves and ability already set)
      # @return [Symbol]
      def adapt_item(item, creature)
        moves = creature.skills_set.map(&:db_symbol)
        type = best_move_type(creature)
        case item
        when *GEM_TYPES.map { |gem_type| :"#{gem_type}_gem" }
          return type ? :"#{type}_gem" : item
        when *PLATES.values
          return type ? PLATES[type] || BOOSTERS[type] : item
        when *BOOSTERS.values, *INCENSES
          return type ? BOOSTERS[type] : item
        when *GEM_TYPES.map { |memory_type| :"#{memory_type}_memory" }
          return item unless type
          return creature.db_symbol == :silvally && type != :normal ? :"#{type}_memory" : PLATES[type] || BOOSTERS[type]
        when :choice_band, :choice_specs
          side = attack_side(creature)
          return :leftovers unless side

          return side == :physical ? :choice_band : :choice_specs
        when :assault_vest
          return moves.any? { |move| data_move(move).category == :status } ? :leftovers : item
        when :eviolite
          return can_evolve?(creature) ? item : :leftovers
        when :flame_orb, :toxic_orb
          return ORB_ABILITIES[item].include?(creature.ability_db_symbol) ? item : :life_orb
        when :black_sludge
          return creature_types(creature).include?(:poison) ? item : :leftovers
        when *SPECIES_ITEMS.keys
          species, replacement = SPECIES_ITEMS[item]
          return species.include?(creature.db_symbol) ? item : replacement
        when *TRICK_ITEMS
          return (moves & TRICK_MOVES).any? ? item : :leftovers
        end
        return mega_stone_for?(item, creature) ? item : :life_orb if mega_stone?(item)

        return item
      end

      # Type of the strongest damaging move, same type attack bonus included
      # @param creature [PFM::Pokemon]
      # @return [Symbol, nil]
      def best_move_type(creature)
        types = creature_types(creature)
        damaging = creature.skills_set.map(&:data).reject { |move| move.category == :status }
        best = damaging.max_by { |move| [move.power, 60].max * (types.include?(move.type) ? 1.5 : 1) }
        return best&.type
      end

      # @param creature [PFM::Pokemon]
      # @return [Array<Symbol>]
      def creature_types(creature)
        return [creature.type1, creature.type2].map { |type_id| data_type(type_id).db_symbol }
      end

      # Tell if the Pokemon has an evolution that isn't a Mega Evolution
      # @param creature [PFM::Pokemon]
      # @return [Boolean]
      def can_evolve?(creature)
        return creature.data.evolutions.any? { |evolution| evolution.conditions.none? { |condition| condition[:type] == :gemme } }
      end

      # Tell if the item is a Mega Stone (used by a Mega Evolution of any species)
      # @param item [Symbol]
      # @return [Boolean]
      def mega_stone?(item)
        @mega_stones ||= each_data_creature.flat_map do |creature|
          creature.forms.flat_map { |form| form.evolutions.map { |evolution| evolution.condition_data(:gemme) } }
        end.compact.to_set.freeze
        return @mega_stones.include?(item)
      end

      # Tell if the Mega Stone makes this Pokemon Mega Evolve
      # @param item [Symbol]
      # @param creature [PFM::Pokemon]
      # @return [Boolean]
      def mega_stone_for?(item, creature)
        return creature.data.evolutions.any? { |evolution| evolution.condition_data(:gemme) == item }
      end
    end
  end
end
