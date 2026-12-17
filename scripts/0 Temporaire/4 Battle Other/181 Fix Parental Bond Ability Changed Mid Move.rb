# Battle::Move#proceed_internal_parental_bond reads user.ability_effect again and again while the
# move runs. The move itself, or the target, can change the user's ability on the way:
# - Role Play, Skill Swap, Doodle used by the Parental Bond user (status moves go through this
#   procedure too): crash `activated` for Battle::Effects::Ability::SandVeil (Randomizer,
#   map 33, foe with Sand Veil);
# - a contact hit on Mummy, Lingering Aroma or Wandering Spirit: the second hit crashed on
#   `first_effect_can_be_applied?` / `attack_number=` for the new ability.
#
# Fix: the procedure keeps the Parental Bond effect it started with. Same body as PSDK otherwise.
module FixParentalBondAbilityChange
  # Internal procedure of the move for Parental Bond Ability
  # @param user [PFM::PokemonBattler] user of the move
  # @param targets [Array<PFM::PokemonBattler>] expected targets
  def proceed_internal_parental_bond(user, targets)
    return user.add_move_to_history(self, targets) unless (actual_targets = proceed_internal_precheck(user, targets))

    effect = user.ability_effect
    effect = nil unless effect.is_a?(Battle::Effects::Ability::ParentalBond)

    post_accuracy_check_effects(user, actual_targets)

    post_accuracy_check_move(user, actual_targets)

    play_animation(user, targets)

    nb_loop = effect&.number_of_attacks || 1
    nb_loop.times do |nb_attack|
      next unless nb_attack == 0 || ((one_target_from_zone_attack(user) || one_target?) && !multi_hit? && !status?)
      next @scene.display_message_and_wait(parse_text(18, 33, PFM::Text::NUMB[1] => nb_attack.to_s)) if targets.any?(&:dead?)

      if nb_attack >= 1
        effect&.activated = true
        scene.visual.show_ability(user)
      end

      effect&.attack_number = nb_attack
      deal_damage(user, actual_targets) &&
        effect_working?(user, actual_targets) &&
        deal_status(user, actual_targets) &&
        deal_stats(user, actual_targets) &&
        (effect.nil? || effect.first_effect_can_be_applied?(be_method) || nb_attack > 0) &&
        deal_effect(user, actual_targets)
    end

    @scene.display_message_and_wait(parse_text(18, 33, PFM::Text::NUMB[1] => nb_loop.to_s)) if effect&.activated
    effect&.activated = false

    user.add_move_to_history(self, actual_targets)
    user.add_successful_move_to_history(self, actual_targets)
    @scene.visual.set_info_state(:move_animation)
    @scene.visual.wait_for_animation
  end
end

Battle::Move.prepend(FixParentalBondAbilityChange)
