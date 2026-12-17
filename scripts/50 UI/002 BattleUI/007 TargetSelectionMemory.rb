module Battle
  class Logic
    # Mémoire (par combat) de la dernière cible manuellement choisie pour un
    # couple (lanceur, attaque), afin que spammer A en double/triple combat
    # revise la même cible qu'au tour précédent.
    # @return [Hash{ Array(PFM::PokemonBattler, Symbol) => Array(Integer, Integer) }]
    def last_chosen_targets
      @last_chosen_targets ||= {}
    end
  end
end

module BattleUI
  class TargetSelection
    # Pré-sélectionne la dernière cible retenue pour ce lanceur/attaque au lieu
    # de toujours revenir sur la première cible valide.
    module ChoiceMemory
      def initialize(viewport, launcher, move, logic)
        super
        return unless @allow_selection

        remembered = logic.last_chosen_targets[[launcher, move.db_symbol]]
        return unless remembered

        remembered_battler = logic.battler(*remembered)
        return unless remembered_battler

        remembered_index = @mons.index(remembered_battler)
        return unless remembered_index

        @index = remembered_index
        update_cursor(true)
      end

      # Mémorise la cible une fois validée avec succès
      def validate
        super
        return unless @result.is_a?(Array)

        @logic.last_chosen_targets[[@launcher, @move.db_symbol]] = @result
      end
    end

    prepend ChoiceMemory
  end
end
