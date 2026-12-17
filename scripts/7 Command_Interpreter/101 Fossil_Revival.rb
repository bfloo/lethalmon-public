# Machine à fossiles de Jérémy (Map024, event 53) : quel fossile donne quel Pokémon, à quel niveau,
# et la résurrection elle-même. L'écran de la machine est dans scripts/50 UI/020 FossilMachine.
module FossilRevival
  # Fossile entier => Pokémon
  SINGLE = {
    helix_fossil: :omanyte, root_fossil: :lileep, claw_fossil: :anorith, dome_fossil: :kabuto,
    armor_fossil: :shieldon, skull_fossil: :cranidos, cover_fossil: :tirtouga, jaw_fossil: :tyrunt,
    sail_fossil: :amaura, old_amber: :aerodactyl, plume_fossil: :archen
  }.freeze
  # Fossiles Gen 8 : [moitié haute, moitié basse] => Pokémon
  PAIRS = {
    %i[fossilized_bird fossilized_drake] => :dracozolt,
    %i[fossilized_bird fossilized_dino] => :arctozolt,
    %i[fossilized_fish fossilized_drake] => :dracovish,
    %i[fossilized_fish fossilized_dino] => :arctovish
  }.freeze
  # Moitiés hautes (Oiseau, Poisson) et basses (Dragon, Aileron), déduites de PAIRS
  TOPS = PAIRS.keys.map(&:first).uniq.freeze
  BOTTOMS = PAIRS.keys.map(&:last).uniq.freeze
  # Tous les fossiles acceptés par la machine, dans l'ordre d'affichage
  ALL = (SINGLE.keys + TOPS + BOTTOMS).freeze
  # Niveau du Pokémon ressuscité selon le nombre de badges
  LEVELS = [5, 15, 20, 30, 42, 51].freeze

  module_function

  # @param item [Symbol, nil]
  # @return [Boolean] si c'est une moitié de fossile Gen 8
  def half?(item)
    return TOPS.include?(item) || BOTTOMS.include?(item)
  end

  # @param item [Symbol, nil] fossile déjà placé
  # @return [Array<Symbol>] moitiés qui s'assemblent avec lui (aucune pour un fossile entier)
  def partners(item)
    return PAIRS.keys.filter_map { |pair| (pair - [item]).first if pair.include?(item) }
  end

  # @param first [Symbol, nil]
  # @param second [Symbol, nil]
  # @return [Symbol, nil] Pokémon obtenu, nil si l'assemblage est incomplet ou impossible
  def result(first = nil, second = nil)
    return SINGLE[first] unless second

    return PAIRS[[first, second]] || PAIRS[[second, first]]
  end

  # @return [Integer] niveau du Pokémon ressuscité
  def level
    return LEVELS[$game_variables[Yuki::Var::Badge_Count].to_i.clamp(0, LEVELS.size - 1)]
  end

  # @param species [Symbol]
  # @param preview [Boolean] aperçu de la machine, jamais shiny (le vrai Pokémon n'est tiré qu'à la résurrection)
  # @return [PFM::Pokemon] Pokémon ressuscité, marqué pour son prix de vente fixe
  def create(species, preview: false)
    revived_species, form = revival(species)
    revivals.delete(species) unless preview
    pokemon = PFM::Pokemon.new(revived_species, level, false, preview, form)
    pokemon.keep_species_from_randomizer # Espèce déjà tirée par #revival
    pokemon.revived_from_fossil = true
    return pokemon
  end

  # Pokémon que ressuscite une espèce de fossile : elle-même, ou son tirage par le mode Pokémon donnés du
  # Randomizer, gardé jusqu'à la résurrection pour que l'aperçu de la machine montre le bon Pokémon
  # @param species [Symbol]
  # @return [Array(Symbol, Integer)] espèce et forme (-1 = forme automatique)
  def revival(species)
    return [species, -1] unless PFM.game_state.randomizer.given_pokemon.enabled?

    return revivals[species] ||= begin
      pokemon = PFM.game_state.randomizer.randomize_given_pokemon(PFM::Pokemon.new(species, level))
      [pokemon.db_symbol, pokemon.form]
    end
  end

  # Tirages en attente de résurrection, oubliés au chargement d'une sauvegarde (comme les starters)
  # @return [Hash{Symbol => Array(Symbol, Integer)}]
  def revivals
    return $game_temp.instance_variable_get(:@fossil_revivals) || $game_temp.instance_variable_set(:@fossil_revivals, {})
  end

  # @param candidates [Array<Symbol>]
  # @return [Array<Symbol>] ceux que le joueur a dans son sac
  def owned(candidates = ALL)
    return candidates.select { |item| PFM.game_state.bag.contain_item?(item) }
  end
end

class Interpreter
  # Le joueur a-t-il au moins un fossile (condition à tester avant d'ouvrir la machine)
  # @return [Boolean]
  def fossil_in_bag?
    return FossilRevival.owned.any?
  end

  # Ouvre la machine à fossiles. Si le joueur valide, son choix est gardé pour revive_fossil.
  def open_fossil_machine
    @fossil_machine_selection = nil
    GamePlay.open_fossil_machine { |scene| @fossil_machine_selection = scene.selection }
  end

  # Le joueur a-t-il validé une résurrection dans la machine
  # @return [Boolean]
  def fossil_machine_validated?
    return !@fossil_machine_selection.nil?
  end

  # Ressuscite le choix validé dans la machine : donne le Pokémon, puis retire un seul exemplaire de chaque
  # fossile utilisé. Rien n'est retiré si le Pokémon n'a pas pu être donné.
  # @return [PFM::Pokemon, nil]
  def revive_fossil
    items = Array(@fossil_machine_selection)
    @fossil_machine_selection = nil
    species = FossilRevival.result(*items)
    return nil unless species && items.all? { |item| PFM.game_state.bag.contain_item?(item) }

    pokemon = receive_pokemon_sequence(FossilRevival.create(species))
    items.each { |item| PFM.game_state.bag.remove_item(item, 1) } if pokemon
    return pokemon
  end
end
