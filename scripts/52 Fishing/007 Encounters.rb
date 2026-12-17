module Fishing
  # Rencontres d'un palier déclarées dans la config (levels / species), sans groupe Studio.
  #
  # Une espèce : [:specie, options]. Options :
  #   form: 1 ou [0, 1]         forme fixe ou tirée au sort à chaque rencontre (0 par défaut)
  #   from: 3                    n'apparaît qu'à partir de 3 badges
  #   3 => :slowbro              à partir de 3 badges, devient Flagadoss (garde la forme)
  #   3 => [:slowbro, 0]         idem avec une forme imposée
  #   3 => nil                   disparaît à partir de 3 badges
  #   levels: { 1 => 10..12 }    niveaux propres à cette espèce pour un nombre de badges précis
  #   rate: 2                    poids dans le palier (1 par défaut)
  module Encounters
    # Réglages communs des groupes générés (mêmes valeurs que les anciens groupes Studio)
    TOOL = :old_rod
    SYSTEM_TAG = :sea
    STEPS_AVERAGE = 30
    # Équivalent des « expandPokemonSetup » par défaut de Studio
    EXTRA = { bonus: [0, 0, 0, 0, 0, 0], loyalty: 70, moves: %i[__undef__ __undef__ __undef__ __undef__] }

    module_function

    # Groupe du palier pour les badges courants (groupe Studio si le palier utilise encore groups:)
    # @param tier [Hash]
    # @return [Studio::Group, nil]
    def group(tier)
      return (group_id = Fishing.group_id(tier)) && data_group(group_id) if tier[:groups]

      entries = entries(tier, Fishing.badge_index)
      return nil if entries.empty?

      return build_group(entries)
    end

    # Rencontres d'un palier pour un nombre de badges (au-delà de levels, la dernière colonne sert)
    # @param tier [Hash]
    # @param badges [Integer]
    # @return [Array<Hash>] { specie:, form:, levels:, rate: } ; form peut être un Array
    def entries(tier, badges)
      levels = tier[:levels]
      return [] unless levels.is_a?(Array) && !levels.empty?

      badges = badges.clamp(0, levels.size - 1)
      return Array(tier[:species]).filter_map { |entry| resolve(entry, badges, levels[badges]) }
    end

    # @param entry [Array] [:specie, options]
    # @param badges [Integer]
    # @param default_levels [Range]
    # @return [Hash, nil]
    def resolve(entry, badges, default_levels)
      specie, options = entry
      options ||= {}
      return nil if options.fetch(:from, 0) > badges

      form = options.fetch(:form, 0)
      options.select { |key, _| key.is_a?(Integer) && key <= badges }.sort.each do |_, evolution|
        return nil if evolution.nil?

        specie, form = evolution.is_a?(Array) ? evolution : [evolution, form]
      end
      levels = options.dig(:levels, badges) || default_levels
      return { specie: specie, form: form, levels: levels, rate: options.fetch(:rate, 1) }
    end

    # @param entries [Array<Hash>]
    # @return [Studio::Group]
    def build_group(entries)
      group = Studio::Group.allocate
      group.instance_variable_set(:@id, -1)
      group.instance_variable_set(:@db_symbol, :fishing_generated)
      group.instance_variable_set(:@system_tag, SYSTEM_TAG)
      group.instance_variable_set(:@terrain_tag, 0)
      group.instance_variable_set(:@tool, TOOL)
      group.instance_variable_set(:@vs_type, :simple)
      group.instance_variable_set(:@custom_conditions, [])
      group.instance_variable_set(:@steps_average, STEPS_AVERAGE)
      group.instance_variable_set(:@encounters, entries.map { |entry| build_encounter(entry) })
      return group
    end

    # @param entry [Hash]
    # @return [Studio::Group::Encounter]
    def build_encounter(entry)
      levels = entry[:levels]
      encounter = Studio::Group::Encounter.allocate
      encounter.instance_variable_set(:@specie, entry[:specie])
      encounter.instance_variable_set(:@form, Array(entry[:form]).sample)
      encounter.instance_variable_set(:@encounter_rate, entry[:rate])
      encounter.instance_variable_set(:@shiny_setup, Studio::Group::Encounter::ShinySetup.new('kind' => 'automatic', 'rate' => -1))
      level_setup = { 'kind' => 'minmax', 'level' => { 'minimumLevel' => levels.min, 'maximumLevel' => levels.max } }
      encounter.instance_variable_set(:@level_setup, Studio::Group::Encounter::LevelSetup.new(level_setup))
      encounter.instance_variable_set(:@extra, EXTRA.transform_values(&:dup))
      return encounter
    end

    # Affiche dans la console qui apparaît, à quel niveau, pour chaque nombre de badges, et signale
    # les espèces ou formes introuvables
    # @param pool_name [Symbol]
    # @return [Integer] nombre d'erreurs trouvées
    def print_table(pool_name)
      pool = Fishing.pool(pool_name)
      return log_error("Pool de pêche inconnu : #{pool_name.inspect}") || 0 unless pool

      errors = 0
      weights = pool[:tiers].sum { |tier| tier[:weight] }.to_f
      pool[:tiers].each_with_index do |tier, index|
        puts format('=== Palier %<index>d (%<percent>.1f %%, difficulté %<difficulty>d, %<motion>s)',
                    index: index, percent: tier[:weight] * 100 / weights, difficulty: tier[:difficulty], motion: tier[:motion])
        next puts("  groupes Studio : #{tier[:groups].inspect}") if tier[:groups]

        tier[:levels].size.times do |badges|
          line = entries(tier, badges).map do |entry|
            errors += 1 unless (valid = valid_entry?(entry))
            "#{entry[:specie]}#{"/#{entry[:form].inspect}" if entry[:form] != 0} #{entry[:levels]}#{" x#{entry[:rate]}" if entry[:rate] != 1}#{' <- INTROUVABLE' unless valid}"
          end
          puts "  #{badges} badge(s) : #{line.join(' | ')}"
        end
      end
      puts "#{errors} erreur(s)"
      return errors
    end

    # @param entry [Hash]
    # @return [Boolean] l'espèce et toutes ses formes existent
    def valid_entry?(entry)
      creature = data_creature(entry[:specie])
      return false unless creature.db_symbol == entry[:specie]

      return Array(entry[:form]).all? { |form| creature.forms.any? { |creature_form| creature_form.form == form } }
    end
  end
end
