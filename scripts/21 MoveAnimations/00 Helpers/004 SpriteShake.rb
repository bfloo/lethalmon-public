# Lateral vibration of a battler: its sprite shakes left and right without leaving its place.
# Used to take a hit (Low Kick) or to tense the body of a charging user (Dragon Dance).
#
# Not to be confused with the two other shakes in this folder:
#   - +battle_screen_shake+ (001 ScreenShake.rb) shakes the WHOLE screen (Earthquake);
#   - +user_lunge+ / +target_lunge+ (002 UserLunge.rb) make a DIRECTED round trip towards the
#     opponent, and are therefore bank-relative.
#
# The amplitude follows a sin(pi * t) envelope: the vibration swells then falls back to zero, with
# no jolt at the start and no abrupt cut at the end — same principle as +sprite_wave+. The sprite
# therefore returns exactly to its starting position (sin(pi) = 0 and sin(2 * pi * count) = 0).

module Yuki
  module Animation
    # Horizontal vibration of a sprite around its position
    class ShakeAnimation < TimedAnimation
      # @param time_to_process [Float] total duration of the shake, in seconds
      # @param on [Object] sprite being shaken (resolved)
      # @param amplitude [Integer] maximum offset in pixels, on either side of the position
      # @param count [Integer] number of complete round trips over the duration
      # @param time_source [#call, Symbol]
      def initialize(time_to_process, on, amplitude, count, time_source: :SCENE_TIME_SOURCE)
        super(time_to_process, :UNICITY_DISTORTION, time_source)
        @on_param = on
        @amplitude = amplitude
        @count = count
      end

      # @param time_factor [Float] between 0 and 1
      def update_internal(time_factor)
        # The starting position is stored on the FIRST update, and definitely not in start(): a
        # Player starts all its sub-animations at once, so reading it in start() would give the
        # position from before the animations that precede this one.
        # It follows that this animation must not start while another one is already offsetting
        # the same sprite, or it records the offset position as its origin and leaves it there.
        @on ||= resolve(@on_param)
        @origin_x ||= @on.x
        envelope = Math.sin(Math::PI * time_factor)
        @on.set_position(@origin_x + @amplitude * envelope * Math.sin(2 * Math::PI * @count * time_factor), @on.y)
      end
    end

    module_function

    # Create a lateral vibration of a battler around its position.
    # No bank-relative variant: the oscillation is symmetric, hence identical on both sides.
    # @param duration [Float] total duration of the shake, in seconds
    # @param on [Symbol] :user or :target
    # @param amplitude [Integer] maximum offset in pixels (6 to 8 reads well)
    # @param count [Integer] number of complete round trips (aim for 10 to 15 per second)
    # @return [ShakeAnimation]
    def sprite_shake(duration, on, amplitude, count)
      return ShakeAnimation.new(duration, on, amplitude, count)
    end
  end
end
