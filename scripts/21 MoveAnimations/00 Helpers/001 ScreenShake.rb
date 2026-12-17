# Screen shake for move animations (Earthquake, Magnitude, Bulldoze...).
#
# The battle background and the battlers share the same viewport, and in 2D the battlebacks are
# exactly screen-sized (320x240): offsetting that viewport would uncover a black band on one edge.
# The background is therefore scaled up by a few percent from its centre for the duration of the
# shake, which creates an invisible margin, then restored.
#
# The interface (HP bars, messages) lives in another viewport and does not shake.

module BattleUI
  class BattleBackground
    # Scale the background from the screen centre to give it an overscan margin
    # @param zoom [Float] scale factor, 1.0 being the normal size
    def shake_overscan=(zoom)
      [@main_background, @terrain_sprite, @move_background].each do |sprite|
        next unless sprite&.bitmap

        sprite.zoom = zoom
        sprite.set_position(((1 - zoom) * sprite.bitmap.width / 2).round, ((1 - zoom) * sprite.bitmap.height / 2).round)
      end
    end
  end
end

module Yuki
  module Animation
    module_function

    # Background scaling during a shake. At 1.05 the margin is 8px wide and 6px high, which covers
    # an amplitude of up to 6px.
    SCREEN_SHAKE_OVERSCAN = 1.05

    # Total duration beyond which a shake is necessarily a typo. Validated settings range from
    # 0.18s (Power Whip) to 2.56s (Trick Room).
    SCREEN_SHAKE_MAX_DURATION = 4.0

    # Create a vertical shake of the battle screen.
    # Each :SIN oscillation ends at 0, so the position is exactly restored.
    # @param count [Integer] number of oscillations
    # @param step [Float] duration of ONE oscillation, in seconds (0.06 to 0.21 across the project)
    # @param amplitude [Integer] amplitude in pixels, scale 2 to 6 (6 being the overscan maximum)
    # @return [Player]
    def battle_screen_shake(count, step, amplitude)
      # `step` is a duration, not an intensity factor: `amplitude` carries the 2-6 scale. Passing an
      # intensity here yields a shake lasting tens of seconds, which blocks the battle.
      if count * step > SCREEN_SHAKE_MAX_DURATION
        raise ArgumentError,
              "battle_screen_shake: #{count} x #{step}s = #{(count * step).round(2)}s of shaking. " \
              '`step` is the duration of ONE oscillation in seconds (0.06 to 0.21 in this project) ' \
              '— `amplitude` is what carries the 2 to 6 scale.'
      end

      return player(
        send_command_to(:background, :shake_overscan=, SCREEN_SHAKE_OVERSCAN),
        *count.times.map { scalar(step, :viewport, :oy=, 0, amplitude, distortion: :SIN) },
        send_command_to(:viewport, :oy=, 0),
        send_command_to(:background, :shake_overscan=, 1.0)
      )
    end
  end
end
