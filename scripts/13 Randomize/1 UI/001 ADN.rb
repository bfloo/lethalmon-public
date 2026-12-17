module UI
  module ChooseStarter
    class ADN < SpriteSheet
      # @param viewport [Viewport] the viewport for rendering
      # @param row [Integer] the number of rows in the sprite sheet
      # @param col [Integer] the number of columns in the sprite sheet
      # @param file_path [String] the resource path for the ADN bitmap
      def initialize(viewport, row, col, file_path = 'starter/adn')
        super(viewport, row, col)
        @animation = nil
        @file_path = file_path
        @axis = :sx=

        init_sprite
        init_animation
      end

      # Update the animation each frame
      def update
        @animation&.update
      end

      # Update the bitmap without resetting the animation
      # @param file_path [String] the new resource path
      def update_resource(file_path)
        return if @file_path == file_path

        @file_path = file_path
        load(@file_path, :interface)
      end

      private

      # Initialize the sprite bitmap and position
      def init_sprite
        load(@file_path, :interface)
        set_position(40, 25)
      end

      # Initialize the looping scroll animation on the sx axis
      def init_animation
        duration = 4
        discreet_animation = Yuki::Animation::DiscreetAnimation.new(duration, self, @axis, 0, 120)
        @animation = Yuki::Animation::TimedLoopAnimation.new(duration, [discreet_animation])
        @animation.start
      end
    end
  end
end
