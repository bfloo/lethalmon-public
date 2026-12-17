# Continuous beam stretched between two battlers.
#
# No engine primitive can stretch a sprite between two points: the required length depends on the
# distance between the battlers, which is only known at runtime. The geometry is therefore
# recomputed every frame, which also lets the beam follow the battlers while they move.
#
# The resource must be drawn horizontally, pointing right, with its origin on its left edge at
# mid-height: that point is anchored on the user, and zoom_x stretches the beam towards the target.
# No bank handling is needed, atan2 flipping the beam on its own when the user stands in bank 1.

module Yuki
  module Animation
    # Stretch a sprite between two other sprites, reorienting it every frame.
    class BeamAnimation < TimedAnimation
      # @param time_to_process [Float] duration in seconds
      # @param beam [Object] the beam sprite (resolved)
      # @param from [Object] origin sprite, typically :user (resolved)
      # @param to [Object] aimed sprite, typically :target (resolved)
      # @param from_offset_y [Integer] origin height relative to the user's feet, negative for its body
      # @param to_offset_y [Integer] arrival height relative to the target's feet
      # @param grow [Boolean] true to extend the beam from 0 to its full length, false to hold it
      # @param unit_width [Integer, nil] displayed width, when the sheet is wider to allow scrolling
      # @param scroll [Float] scrolling speed of the pattern along the beam, in pixels per second
      # @param scroll_from [Float] initial pattern position, to chain phases without a jump
      # @param distortion [#call, Symbol]
      # @param time_source [#call, Symbol]
      def initialize(time_to_process, beam, from, to, from_offset_y, to_offset_y, grow: true,
                     unit_width: nil, scroll: 0, scroll_from: 0,
                     distortion: :UNICITY_DISTORTION, time_source: :SCENE_TIME_SOURCE)
        super(time_to_process, distortion, time_source)
        @beam_param = beam
        @from_param = from
        @to_param = to
        @from_offset_y = from_offset_y
        @to_offset_y = to_offset_y
        @grow = grow
        @unit_width = unit_width
        @scroll = scroll
        @scroll_from = scroll_from
        @duration = time_to_process
      end

      # Resolve the three sprites, without reading any of their state.
      # @param begin_offset [Float]
      # @return [self]
      def start(begin_offset = 0)
        super
        @beam = resolve(@beam_param)
        @from = resolve(@from_param)
        @to = resolve(@to_param)
        return self
      end

      # The angle is negated because angle= turns counter-clockwise while the screen y axis points
      # down. Scrolling moves a window of unit_width over a wider looping sheet, so the sheet must
      # be at least twice that width and its pattern must loop exactly.
      # @param time_factor [Float] between 0 and 1
      def update_internal(time_factor)
        start_x = @from.x
        start_y = @from.y + @from_offset_y
        delta_x = @to.x - start_x
        delta_y = @to.y + @to_offset_y - start_y
        length = Math.sqrt(delta_x * delta_x + delta_y * delta_y)
        width = @unit_width || @beam.bitmap.width

        @beam.set_position(start_x, start_y)
        @beam.angle = -Math.atan2(delta_y, delta_x) * 180 / Math::PI

        if @scroll != 0
          travelled = @scroll_from + @scroll * @duration * time_factor
          @beam.set_rect(travelled.to_i % width, 0, width, @beam.bitmap.height)
        elsif @unit_width
          @beam.set_rect(0, 0, width, @beam.bitmap.height)
        end

        @beam.zoom_x = (@grow ? length * time_factor : length) / width
      end
    end

    module_function

    # Stretch a continuous beam from the user to the target.
    # @param duration [Float] duration in seconds
    # @param beam [Symbol, String] name of the beam sprite in the resolver
    # @param from [Symbol] origin sprite, :user in general
    # @param to [Symbol] aimed sprite, :target in general
    # @param from_offset_y [Integer] start height relative to the feet, negative for the body
    # @param to_offset_y [Integer] arrival height relative to the target's feet
    # @param grow [Boolean] true to extend the beam, false to hold it stretched
    # @param unit_width [Integer, nil] displayed width, if the sheet is wider
    # @param scroll [Float] scrolling speed of the pattern, in pixels per second
    # @param scroll_from [Float] initial pattern position
    # @return [BeamAnimation]
    def beam(duration, beam, from, to, from_offset_y, to_offset_y, grow: true, unit_width: nil,
             scroll: 0, scroll_from: 0)
      return BeamAnimation.new(duration, beam, from, to, from_offset_y, to_offset_y, grow: grow,
                                                                                     unit_width: unit_width,
                                                                                     scroll: scroll,
                                                                                     scroll_from: scroll_from)
    end
  end
end
