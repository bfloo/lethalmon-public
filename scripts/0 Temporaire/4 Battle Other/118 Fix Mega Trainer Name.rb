# The pre-mega-evolution message ("X réagit au méga bracelet de <dresseur>") sources the trainer
# name from @user.trainer_name, i.e. PFM::Pokemon#trainer_name, the Pokemon's Original Trainer.
# That ivar defaults to $trainer.name (the player) whenever a Pokemon is created without an explicit
# :trainer_name option (catch_data_initialize, 001 Initialize.rb) — which is the case for every AI
# trainer party built via add_party. So an enemy trainer mega evolving showed the player's name
# instead of the enemy's.
#
# The correct source is Battle::Logic::BattleInfo#trainer_name(battler), which looks up the name
# registered for that battler's bank/party via add_party — already used the same way by
# Battle::Actions::Switch (005 Switch.rb) for its switch-out/switch-in messages.
module Battle
  module Actions
    class Mega
      module FixTrainerName
        private

        def pre_mega_evolution_message
          trainer_name = @scene.battle_info.trainer_name(@user)
          mega_evolution_with_mega_stone = @user.data.evolutions.find { |evolution| evolution.condition_data(:gemme) == @user.battle_item_db_symbol }
          return parse_text_with_pokemon(19, 1247, @user, PFM::Text::TRNAME[1] => trainer_name) unless mega_evolution_with_mega_stone

          return parse_text_with_pokemon(
            19, 1165, @user,
            PFM::Text::PKNICK[0] => @user.given_name,
            PFM::Text::ITEM2[2] => @user.item_name,
            PFM::Text::TRNAME[1] => trainer_name,
            PFM::Text::ITEM2[3] => @scene.logic.mega_evolve.mega_tool_name(@user)
          )
        end
      end
      prepend FixTrainerName
    end
  end
end
