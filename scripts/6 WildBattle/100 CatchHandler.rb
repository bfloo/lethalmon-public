module Battle
  class Logic
    class CatchHandler < ChangeHandlerBase


      # Get the right catch rate of the target depending on the ball used
      # @param target [PFM::PokemonBattler]
      # @param pkm_ally [PFM::PokemonBattler]
      # @param ball [Studio::BallItem] db_symbol of the used ball
      def catch_rate(target, pkm_ally, ball)
        return (target.rareness * 0.1) if ULTRA_BEAST.include?(target.db_symbol) && ball.db_symbol != :beast_ball
        return (target.rareness * 5) if ULTRA_BEAST.include?(target.db_symbol) && ball.db_symbol == :beast_ball
        return BALL_RATE_CALCULATION[ball.db_symbol].call(target, pkm_ally) if BALL_RATE_CALCULATION.keys.include?(ball.db_symbol)

        return target.rareness
      end

      # Function that try to catch the targeted Pokemon
      # @param target [PFM::PokemonBattler]
      # @param pkm_ally [PFM::PokemonBattler]
      # @param ball [Studio::BallItem] db_symbol of the used ball
      # @return [Boolean] if capture was successful
      def try_to_catch_pokemon(target, pkm_ally, ball)
        log_data("# FR: try_to_catch_pokemon(#{target}, #{pkm_ally}, #{ball})")
        @bounces = 0
        @scene.message_window.blocking = true
        @scene.message_window.wait_input = true
        return false if ball_blocked?(target, ball)

        # For the TCard : $gv[123] = Number of Poké Balls threw
        $game_variables[123] += 1
        catching_procedure(target, pkm_ally, ball)
        show_message_and_animation(target, ball, @bounces, caught?)
        return caught?
      end

      def ball_blocked_for_legendary?(target, ball)
        return false unless $game_switches[Yuki::Sw::BT_NoCatchLegendary]
        $bag.add_item(ball.db_symbol)
        @scene.display_message_and_wait(ext_text(1, 13))
        puts "BT_NoCatchLegendary"
        return true
      end

      def ball_blocked_lethalmon?(target, ball)
        return false unless $game_switches[Yuki::Sw::BT_NoCatchLethalmon]
        $bag.add_item(ball.db_symbol)
        @scene.display_message_and_wait(ext_text(1, 15))
        puts "BT_NoCatch"
        return true
      end

      module CatchHandlerLethalmon
        # Check if the ball is blocked
        # @param target [PFM::PokemonBattler]
        # @param ball [Studio::BallItem]
        # @return [Boolean] if the ball was blocked
        def ball_blocked?(target, ball)
          result = super
          result ||= ball_blocked_lethalmon?(target, ball)
          result ||= ball_blocked_for_legendary?(target, ball)
          return result
        end
      end

      prepend CatchHandlerLethalmon
    end
  end
end