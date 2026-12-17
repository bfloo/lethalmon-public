module Battle
  class Move
    # Fix Saisie (Snatch) : reprend le user remappé mémorisé par proceed_internal_precheck
    # (cf. "1 Snatch/122 Procedure Precheck.rb") pour que les deal_* et l'historique s'appliquent
    # au voleur, comme le fait déjà execution_turn des capacités TwoTurn.
    private

    # Internal procedure of the move
    # @param user [PFM::PokemonBattler] user of the move
    # @param targets [Array<PFM::PokemonBattler>] expected targets
    def proceed_internal(user, targets)
      return user.add_move_to_history(self, targets) unless (actual_targets = proceed_internal_precheck(user, targets))

      user = @remapped_user || user

      post_accuracy_check_effects(user, actual_targets)

      post_accuracy_check_move(user, actual_targets)

      play_animation(user, targets) if move_animation_playable?(user, actual_targets)

      deal_damage(user, actual_targets) &&
        effect_working?(user, actual_targets) &&
        deal_status(user, actual_targets) &&
        deal_stats(user, actual_targets) &&
        deal_effect(user, actual_targets)

      user.add_move_to_history(self, actual_targets)
      user.add_successful_move_to_history(self, actual_targets)
      @scene.visual.set_info_state(:move_animation)
      @scene.visual.wait_for_animation
    end
  end
end
