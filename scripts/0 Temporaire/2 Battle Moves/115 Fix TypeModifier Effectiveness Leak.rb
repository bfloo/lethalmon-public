module Battle
  class Move
    module TypeModifierEffectivenessLeakFix
      # type_modifier is meant to be a standalone effectiveness preview (used by AI scoring, the
      # in-battle effectiveness tooltip, Anticipation, Wonder Guard, Protect, Endeavor...), but its
      # calc_type_n_multiplier calls accumulate onto the same @effectiveness ivar that damages() uses,
      # without ever resetting it themselves (damages resets it at its own start, type_modifier doesn't).
      # Since a Pokemon's Move instances persist across the whole battle instead of being recreated each
      # turn, and the AI calls type_modifier once per move it scores, @effectiveness keeps compounding
      # across every single call instead of starting fresh each time.
      def type_modifier(user, target)
        @effectiveness = 1
        super
      end
    end

    prepend TypeModifierEffectivenessLeakFix
  end
end
