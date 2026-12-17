module PFM
  # Gestion des types de CT débloqués en dehors d'une victoire d'arène
  class TypeGot
    # Types qui ne correspondent à aucune arène, accessibles uniquement par la CT bonus
    # @note Un type qui reçoit son arène dans Gyms::META sort automatiquement de cette
    #   liste (voir bonus_only_types), il suffit ensuite de le retirer d'ici
    # Plus utilisé depuis qu'on a ajouté toutes les arènes
    TYPE_TO_GET = {
    }
    # Initialisation de l'objet
    def initialize
      @types = [] # Tableau pour stocker les types obtenus
    end

    # Ajoute un type s'il n'est pas déjà obtenu
    # @note Si le type correspond à une arène, celle-ci sort du pool : le joueur ne sera
    #   plus envoyé dans une arène dont il possède déjà les CT
    # @param type [Symbol] le type à ajouter
    # @return [Boolean] si le type a été ajouté
    def add_type(type)
      return false if @types.include?(type)

      @types << type
      Gyms.mark_tm_unlocked(type)
      true
    end

    # Ajoute un type aléatoire non encore obtenu
    # @return [Symbol, nil] le type ajouté ou nil s'il n'y a plus de type disponible
    def add_random_type
      available_types = available_types_for_bonus

      return nil if available_types.empty?

      type = available_types.sample
      add_type(type)
      type
    end

    # Types que la CT bonus peut encore accorder : les types sans arène pas encore
    # obtenus, plus les types des arènes que le joueur n'a pas affrontées
    # @return [Array<Symbol>] la liste des types tirables
    def available_types_for_bonus
      (bonus_only_types - list_types) | Gyms.types_available_for_tm_bonus
    end

    # Types sans arène, que seule la CT bonus peut accorder
    # @note Un type qui a une arène passe par le pool d'arènes, sinon la CT bonus
    #   pourrait l'accorder alors que le joueur l'a déjà affronté ou gagné
    # @return [Array<Symbol>]
    def bonus_only_types
      TYPE_TO_GET.keys - Gyms.gym_types
    end

    # Récupérer le type à un index spécifique
    # @param index [Integer] l'index à récupérer
    # @return [String, nil] le type ou nil si inexistant
    def get_type(index)
      @types[index]
    end

    # Retourne la liste des types obtenus par le joueur
    # @return [Array<String>] Liste des types obtenus
    def list_types
      @types.compact # Retourne les types définis
    end
  end

  class GameState
    # Gestion des types vaincus
    # @return [PFM::TypeWon]
    attr_accessor :type_got

    # Initialisation de l'objet TypeWon lors de la création d'une nouvelle partie
    on_player_initialize(:type_got) { @type_got = PFM::TypeGot.new }

    # Sauvegarde dans une variable globale pour un accès facile
    on_expand_global_variables(:type_got) do
      $type_got = @type_got
    end
  end
end
