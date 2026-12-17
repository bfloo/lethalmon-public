module Battle
  class Move
    # Fix Saisie (Snatch) : le user remappé par proceed_battlers_remap était perdu (seules les cibles
    # étaient retournées), donc les capacités auto-ciblées (SelfStat/SelfStatus/Clonage) s'appliquaient
    # toujours au lanceur d'origine. Le user remappé est mémorisé dans @remapped_user, relu par
    # proceed_internal (cf. "1 Snatch/120 Procedure.rb"), sans changer le contrat de retour
    # (DragonDarts et proceed_internal_parental_bond appellent aussi cette méthode).
    private

    # Internal precheck of the move procedure
    # @param user [PFM::PokemonBattler] user of the move
    # @param targets [Array<PFM::PokemonBattler>] expected targets
    # @return [Array<PFM::PokemonBattler>, nil] the actual targets if the move can proceed, nil otherwise
    # @note this function is responsive of calling on_move_failure and checking all the things related to target/user in regard of move usability
    # @note the order of the steps below mirrors the canonical turn sequence and must not be reordered without a full move-system review
    def proceed_internal_precheck(user, targets)
      @remapped_user = nil

      return handle_unusable_by_user(user, targets) unless move_usable_by_user(user, targets)

      usage_message(user)

      pre_accuracy_check_effects(user, targets)
      return handle_no_target(user, targets) if targets.all?(&:dead?)

      # proceed_move_accuracy displays the miss message itself
      actual_targets = proceed_move_accuracy(user, targets)
      return handle_accuracy_failure(user, targets) if actual_targets.empty?

      user, actual_targets = proceed_battlers_remap(user, actual_targets)
      @remapped_user = user

      # accuracy_immunity_test displays a message for each accuracy fail
      actual_targets = accuracy_immunity_test(user, actual_targets)
      return handle_immunity_failure(user, targets) if actual_targets.none?

      return actual_targets
    end
  end
end
