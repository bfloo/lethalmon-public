module GamePlay
  # Options scene
  class Options
    include OptionsMixin
    def create_base_ui
      @base_ui = UI::OptionsUI.new(@viewport, button_texts)
    end

    def create_buttons
      @buttons = @order.map.with_index do |sym, index|
        next nil unless @options[sym]

        UI::Options::Button.new(@button_viewport, index, @options[sym])
      end.compact
      @arrow = UI::Options::Arrow.new(@button_viewport)
      @arrow.oy -= (@buttons.first&.stack&.first&.height || 0) / 2
      @arrow.x += 1
      @max_index = @buttons.size - 1
    end

    def create_frame
      @frame = Sprite.new(@viewport).set_bitmap('options/frame_load', :interface)
      @text = UI::SpriteStack.new(@viewport)
      @text.add_text(239, 5, 0, 16, text_get(42, 0), 1, 1, color: 32)
    end

    def reload_texts
      @buttons.each do |button|
        sym = @options.key(button.option)
        next unless sym  # ← skip si l'option n'est pas trouvée
        
        option_def = PREDEFINED_OPTIONS[sym]
        next unless option_def  # ← skip si pas dans PREDEFINED_OPTIONS
        
        options_text = option_def[3]
        if options_text.is_a?(String)
          button.option.values_text = parse_string(options_text)
        else
          button.option.values_text = options_text.map { |option_text| get_text(option_text) }
        end
        button.option.name = get_text(option_def[4])
        button.option.description = get_text(option_def[5])
      end
      @buttons.each(&:reload_texts)
    end
  end
end