# Fix verrou des objets Choix (Choice Band/Specs/Scarf) et du talent Gorilla Tactics :
# PSDK ajoute à move_history aussi les attaques empêchées avant d'être lancées (peur, paralysie,
# gel, sommeil, confusion, attirance, Provoc...), et le verrou se base sur la dernière entrée de
# cet historique. Résultat : un Pokémon Choix apeuré à sa 1re attaque restait verrouillé dessus.
#
# Comme dans les jeux officiels, une attaque bloquée par un effet avant son lancement (aucun PP
# dépensé) ne pose pas le verrou ; un verrou déjà posé est conservé. Une attaque lancée qui rate
# ou échoue ("Mais cela échoue !", esquive, immunité) verrouille toujours.
#
# Le marqueur est posé par Battle::Move#move_usable_by_user de base (seul endroit où les effets
# renvoient :prevent, avant decrease_pp) et consommé par add_move_to_history. Les checks propres
# aux attaques (FakeOut, SuckerPunch...) appellent super avant d'échouer : ils comptent comme lancés.
#
# Référence : Pokémon Showdown (la volatile choicelock est posée en onModifyMove, après BeforeMove
# et le retrait des PP). Powder (onTryMove), Armor Tail (onFoeTryMove) et Good as Gold (onTryHit)
# bloquent après ce point : l'attaque verrouille, alors que PSDK les traite dans
# on_move_prevention_user comme Taunt. Ces trois effets lèvent donc un marqueur "lancée malgré tout".
#
# handle_unusable_by_user n'est pas utilisé comme point d'accroche : il est aussi appelé quand le
# check propre à l'attaque échoue (FakeOut...), ce qui doit verrouiller.
module PFM
  class PokemonBattler
    class MoveHistory
      # Indique si l'attaque a été empêchée par un effet avant d'être lancée
      # @return [Boolean]
      attr_accessor :prevented_before_use
    end

    # Marqueur posé par Battle::Move#move_usable_by_user, consommé par add_move_to_history
    # @return [Boolean]
    attr_writer :move_prevented_before_use

    # Marqueur posé par les effets qui bloquent l'attaque après son lancement (Powder, Armor Tail, Good as Gold)
    # @return [Boolean]
    attr_accessor :move_launched_despite_prevention

    module PreventedMoveHistory
      # Add a move to the move history
      # @param move [Battle::Move]
      # @param targets [Array<PFM::PokemonBattler>]
      def add_move_to_history(move, targets)
        result = super
        @move_history.last.prevented_before_use = @move_prevented_before_use
        @move_prevented_before_use = false
        return result
      end
    end
    prepend PreventedMoveHistory

    # Dernière attaque réellement lancée (hors Lutte)
    # @return [PFM::PokemonBattler::MoveHistory, nil]
    def last_launched_move_history
      @move_history.reverse_each { |history| return history if history.db_symbol != :struggle && !history.prevented_before_use }
      return nil
    end

    # Verrou commun des objets Choix et de Gorilla Tactics (appelé par leurs can_be_used?, cf. scripts/10 Battle)
    # @param move [Battle::Move]
    # @return [Boolean] si le verrou autorise cette attaque
    def choice_lock_allows?(move)
      return true if move.db_symbol == :struggle
      return true unless (last_move = last_launched_move_history)
      return true if last_move.db_symbol == move.db_symbol

      # `<=` handles self-switch moves (e.g. U-turn) followed by a same-turn re-entry via the trainer switch prompt
      return last_move.turn <= @last_sent_turn
    end
  end
end

module Battle
  class Move
    module PreventedBeforeUseTracking
      # Function that tests if the user is able to use the move
      # @param user [PFM::PokemonBattler] user of the move
      # @param targets [Array<PFM::PokemonBattler>] expected targets
      # @return [Boolean] if the procedure can continue
      def move_usable_by_user(user, targets)
        user.move_launched_despite_prevention = false
        usable = super
        user.move_prevented_before_use = !usable && !user.move_launched_despite_prevention
        return usable
      end
    end
    prepend PreventedBeforeUseTracking
  end

  module Effects
    # Effets dont le blocage compte comme une attaque lancée (elle verrouille l'objet Choix)
    module PreventionAfterLaunch
      # Function called when we try to use a move as the user (returns :prevent if user fails)
      # @param user [PFM::PokemonBattler]
      # @param targets [Array<PFM::PokemonBattler>]
      # @param move [Battle::Move]
      # @return [:prevent, nil] :prevent if the move cannot continue
      def on_move_prevention_user(user, targets, move)
        result = super
        user.move_launched_despite_prevention = true if result == :prevent
        return result
      end
    end

    Powder.prepend(PreventionAfterLaunch)
    Ability::ArmorTail.prepend(PreventionAfterLaunch)
    Ability::GoodAsGold.prepend(PreventionAfterLaunch)
  end
end
