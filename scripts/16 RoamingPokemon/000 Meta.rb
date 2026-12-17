module RoamingPokemon
  # @return [Symbol] comportement : fade et fuit le joueur
  BEHAVIOR_FLEEING = :fleeing
  # @return [Symbol] comportement : charge le joueur
  BEHAVIOR_AGGRESSIVE = :aggressive
  # @return [Hash{Symbol => Integer}] battle_id par défaut par comportement
  DEFAULT_BATTLE_IDS = { BEHAVIOR_FLEEING => 1, BEHAVIOR_AGGRESSIVE => 4 }
  # @return [Integer] rayon de détection par défaut (tiles²)
  DEFAULT_DETECTION_RADIUS = 16
  # @return [Integer] perte d'opacité par frame pour un fleeing détecté
  FLEEING_OPACITY_STEP = 4
  # @return [Integer] seuil d'opacité à partir duquel un fleeing disparaît
  FLEEING_OPACITY_VANISH = 15
  # @return [Integer] fréquence de déplacement idle (1/N par frame)
  DEFAULT_IDLE_FREQUENCY = 100
  # @return [Integer] dénominateur du roll shiny par entrée (1/N par save)
  SHINY_DENOMINATOR = 128
  # @return [Integer] nombre d'IV parfaites par défaut d'un aggressive
  AGGRESSIVE_PERFECT_IV_COUNT = 3
  # @return [Integer] valeur d'une IV parfaite
  PERFECT_IV_VALUE = 31
  # @return [Integer] index du talent caché dans les abilities d'une CreatureForm
  HIDDEN_ABILITY_INDEX = 2
  # @return [Array<Symbol>] clés du hash d'un palier propres à l'espèce, retirées
  #   quand le Randomizer la remplace
  RANDOMIZER_DROPPED_KEYS = %i[moves ability].freeze

  # Registre des Pokémon errants. Voir README.md pour l'API complète.
  META = { ROAMING_POKEMON: [] }

  # Enregistre une entrée roaming.
  # À appeler depuis un fichier chargé après 000 Meta.rb.
  #
  # @param entry [Hash] configuration (cf. README.md)
  # @return [void]
  def self.register(**entry)
    META[:ROAMING_POKEMON] << entry
  end
end
