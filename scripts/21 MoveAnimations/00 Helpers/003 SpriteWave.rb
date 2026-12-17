# Ripples a battler's sprite horizontally (a wave-warp effect), used for psychic-type moves.
#
# Used from the TARGET's animation so the engine duplicates it on every target in a double
# battle:
#
#   animation_target = ya.sprite_wave(1.2, :target)
#
# The shader cannot be created at registration time since animations are Marshal-dumped and a
# Shader is not serializable. It is instantiated in start(), and the sprite's original shader is
# restored as soon as the animation ends, or the target would stay warped for the rest of the
# battle.

Shader.register(:battle_wave, 'graphics/shaders/battle_wave.frag',
                color_process: true, tone_process: true, alpha_process: true)

module Yuki
  module Animation
    # Temporarily applies the wave shader to a resolved sprite.
    class SpriteWaveAnimation < TimedAnimation
      # @param time_to_process [Float] duration of the effect in seconds
      # @param on [Symbol, Object] rippled sprite (resolved), typically :target
      # @param amplitude [Float] max horizontal offset, as a fraction of the width (0.03 = 3%)
      # @param frequency [Float] number of visible ripples over the sprite's height
      # @param speed [Float] scroll speed of the wave, in cycles per second
      # @param distortion [#call, Symbol]
      # @param time_source [#call, Symbol]
      def initialize(time_to_process, on, amplitude: 0.03, frequency: 3, speed: 2,
                     distortion: :UNICITY_DISTORTION, time_source: :SCENE_TIME_SOURCE)
        super(time_to_process, distortion, time_source)
        @on_param = on
        @amplitude = amplitude
        @frequency = frequency
        @speed = speed
      end

      # Applies the wave shader, remembering the sprite's previous one.
      # @param begin_offset [Float]
      # @return [self]
      def start(begin_offset = 0)
        super
        @on = resolve(@on_param)
        @previous_shader = @on.shader
        @shader = Shader.create(:battle_wave)
        @shader.set_float_uniform('wave_frequency', @frequency)
        @shader.set_float_uniform('wave_speed', @speed)
        @shader.set_float_uniform('wave_amplitude', 0)
        @shader.set_float_uniform('wave_time', 0)
        @on.shader = @shader
        return self
      end

      # Restores the sprite's shader as soon as the animation has run to completion.
      # (TimedAnimation#update calls update_internal(1) one last time then sets
      # @played_until_end; it is the only guaranteed exit point of a finished animation.)
      # @return [self]
      def update
        super
        restore_shader if @shader && @played_until_end
        return self
      end

      private

      # @param time_factor [Float] between 0 and 1
      def update_internal(time_factor)
        return unless @shader

        @shader.set_float_uniform('wave_time', time_factor * @time_to_process)
        # Amplitude ramps up then back to zero, so the effect doesn't cut off abruptly on the last frame.
        @shader.set_float_uniform('wave_amplitude', @amplitude * Math.sin(time_factor * Math::PI))
      end

      def restore_shader
        @on.shader = @previous_shader
        @shader = nil
      end
    end

    module_function

    # Makes a sprite ripple for a short duration.
    # @param duration [Float] duration of the effect in seconds
    # @param on [Symbol, Object] rippled sprite, typically :target
    # @return [SpriteWaveAnimation]
    def sprite_wave(duration, on, amplitude: 0.03, frequency: 3, speed: 2)
      return SpriteWaveAnimation.new(duration, on, amplitude: amplitude, frequency: frequency, speed: speed)
    end
  end
end
