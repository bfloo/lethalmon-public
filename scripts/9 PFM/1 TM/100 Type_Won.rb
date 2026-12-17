module PFM
  # Gestion des types d'arènes vaincus
  class TypeWon
    TYPE_TO_BADGE = {
      water: 0,
      steel: 1,
      fighting: 2,
      rock: 3,
      flying: 4,
      fairy: 5,
      fire: 6,
      psychic: 7,
      ground: 8,
      grass: 9,
      ghost: 10,
      ice: 11,
      dark: 12,
      normal: 13,
      poison: 14,
      dragon: 15,
      bug: 16,
      electric: 17
    }
    # Initialisation de l'objet
    def initialize
      @types = [] # Tableau pour stocker les types vaincus
    end

    # Ajouter un type à un index spécifique
    # @param type [Symbol] le type à ajouter
    # @param index [Integer] l'index auquel ajouter le type
    def add_type(type, index)
      @types.fill(nil, @types.size...index) if index >= @types.size
      @types[index] = type # Stockage simple

      type_badge = TYPE_TO_BADGE[type]
      $trainer.set_badge(index + 1, 1, true, type_badge)
    end
    

    # Récupérer le type à un index spécifique
    # @param index [Integer] l'index à récupérer
    # @return [String, nil] le type ou nil si inexistant
    def get_type(index)
      @types[index]
    end
    
    # Retourne la liste des types vaincus par le joueur
    # @return [Array<String>] Liste des types vaincus
    def list_types
      @types.compact # Retourne les types définis
    end   
  end

  class GameState
    # Gestion des types vaincus
    # @return [PFM::TypeWon]
    attr_accessor :type_won

    # Initialisation de l'objet TypeWon lors de la création d'une nouvelle partie
    on_player_initialize(:type_won) { @type_won = PFM::TypeWon.new }

    # Sauvegarde dans une variable globale pour un accès facile
    on_expand_global_variables(:type_won) do
      $type_won = @type_won
    end
  end
end
