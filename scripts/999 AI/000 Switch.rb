module Battle
  module AI
    class Base
      # Function returning pokemon to switch with on request
      # @param who [PFM::PokemonBattler]
      # @return [PFM::PokemonBattler, nil]
      def request_switch(who)
        actions = clean_switch_actions(switch_actions_generate_for(who))
        return nil if actions.empty?

        if $game_switches[Yuki::Sw::SWITCH_AI_DJ20]
          best = actions.compact.min_by do |score, action|
            action.with.level
          end
        else
          best = actions.compact.shuffle(random: @scene.logic.generic_rng).max_by(&:first)
        end
        Debug::AiWindow.append(self, actions.compact) if defined?(Debug::AiWindow)
        return best.last.with
      end
    end
  end
  module Actions
    # Class describing the usage of switching out a Pokemon
    class Switch < Base
      # Show the switch in message
      def switch_in_message
        correct_id = $game_switches[Yuki::Sw::SWITCH_AI_DJ20] ? 291 : 18
        msg_id = @with.from_party? ? (22 + @with.hp % 2) : correct_id
        hash = {
          PFM::Text::TRNAME[0] => @scene.battle_info.trainer_name(@with),
          PFM::Text::PKNICK[0] => @with.given_name,
          PFM::Text::PKNICK[1] => @with.given_name
        }
        message = parse_text(18, msg_id, hash)
        @scene.display_message_and_wait(message)
      end
    end
  end
end