module UI
  class GameConfig < GenericBase
    # Return the name of the button background
    # @return [String]
    def button_background_filename
    end

    def background_filename
      'tcard/load_background'
    end
    def create_background_animation
    end
  end
end