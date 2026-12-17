module GamePlay
  class Move_Reminder
    module FusionGuardPatch
      # Block exit in fusion mode (4) if the Pokemon has no moves
      def action_b
        if @mode == 4 && @pokemon.skills_set.empty?
          play_buzzer_se
          return
        end

        return super
      end
    end
    prepend FusionGuardPatch
  end
end