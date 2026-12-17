# Short back-and-forth movement of a battler towards its target, to give weight to a physical hit
# (tackles, headbutts, shoulder charges...).
#
# Modelled on EllipseAnimation: a single animation setting the position through set_position, rather
# than two parallel animations writing x and y separately.

module Yuki
  module Animation
    # Back-and-forth movement of a sprite from its current position
    class LungeAnimation < TimedAnimation
      # @param time_to_process [Float] total duration of the round trip, in seconds
      # @param on [Object] sprite being moved (resolved)
      # @param delta_x [Integer] maximum horizontal offset
      # @param delta_y [Integer] maximum vertical offset (negative goes up)
      # @param distortion [#call, Symbol] :SQUARE010_DISTORTION goes from 0 to 1 then back to 0,
      #   which guarantees an exact return to the starting position
      # @param time_source [#call, Symbol]
      def initialize(time_to_process, on, delta_x, delta_y, distortion: :SQUARE010_DISTORTION, time_source: :SCENE_TIME_SOURCE)
        super(time_to_process, distortion, time_source)
        @on_param = on
        @delta_x = delta_x
        @delta_y = delta_y
      end

      # Store the starting position on start
      # @param begin_offset [Float]
      # @return [self]
      def start(begin_offset = 0)
        super
        @on = resolve(@on_param)
        @origin_x = @on.x
        @origin_y = @on.y
        return self
      end

      # @param time_factor [Float] between 0 and 1
      def update_internal(time_factor)
        @on.set_position(@origin_x + @delta_x * time_factor, @origin_y + @delta_y * time_factor)
      end
    end

    module_function

    # Create a bank-relative lunge of the user towards its target.
    # The diagonal flips between banks, following the same convention as bank-relative origins and
    # the Tail Whip / Quick Attack ellipse: bank 0 (player, bottom left) goes up-right, bank 1
    # (enemy) goes down-left.
    # Two animations writing the position of the same sprite must never start at different times:
    # whichever starts second records the already-offset position as its origin and leaves the
    # sprite there. Simultaneous starts are safe.
    # @param duration [Float] total duration of the round trip, in seconds
    # @param delta_x [Integer] horizontal offset for bank 0
    # @param delta_y [Integer] vertical offset for bank 0 (negative goes up)
    # @return [UserBankRelativeAnimation]
    def user_lunge(duration, delta_x, delta_y)
      return user_bank_relative_animation([
        LungeAnimation.new(duration, :user, delta_x, delta_y),  # Bank 0 (player)
        LungeAnimation.new(duration, :user, -delta_x, -delta_y) # Bank 1 (enemy)
      ])
    end

    # Back-and-forth movement of a sprite in an ABSOLUTE direction, without flipping per bank.
    # Unlike +user_lunge+ and +target_lunge+, the direction does not depend on the user's side: keep
    # this for movements whose direction belongs to the screen, typically an upward pull (Lick,
    # where the target is dragged up regardless of the side).
    # @param duration [Float] total duration of the round trip, in seconds
    # @param on [Symbol] :user or :target
    # @param delta_x [Integer] horizontal offset
    # @param delta_y [Integer] vertical offset (negative goes up)
    # @return [LungeAnimation]
    def sprite_lunge(duration, on, delta_x, delta_y)
      return LungeAnimation.new(duration, on, delta_x, delta_y)
    end

    # Knockback of the target under an impact, to play alongside the user's lunge.
    # The reference side stays the USER's, since the hit direction comes from them: the target is
    # therefore pushed in the same direction as the charge, hence the same signs as +user_lunge+.
    # Keep the amplitude below the lunge's, otherwise the target looks like it is fleeing.
    # @param duration [Float] total duration of the round trip, in seconds
    # @param delta_x [Integer] horizontal offset when the user is in bank 0
    # @param delta_y [Integer] vertical offset when the user is in bank 0 (negative goes up)
    # @return [UserBankRelativeAnimation]
    def target_lunge(duration, delta_x, delta_y)
      return user_bank_relative_animation([
        LungeAnimation.new(duration, :target, delta_x, delta_y),  # User in bank 0 (player)
        LungeAnimation.new(duration, :target, -delta_x, -delta_y) # User in bank 1 (enemy)
      ])
    end
  end
end
