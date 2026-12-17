module Yuki
  module Animation
    module_function
    class TextShowAnimation < TimedAnimation
      def initialize(time_to_process, on, a, b, distortion: :UNICITY_DISTORTION, time_source: :SCENE_TIME_SOURCE)
        super(time_to_process, distortion, time_source)
        @on_param = on
        @origin_text = a
        @final_text = b
      end

      def start(begin_offset = 0)
        super
        @on = resolve(@on_param)
        @on.text = @origin_text
        @text_diff = @final_text.length - @origin_text.length
      end

      def update_internal(time_factor)
        index = time_factor * @text_diff
        @on.text = @origin_text + @final_text[0...index.to_i]
      end
    end
  end
end