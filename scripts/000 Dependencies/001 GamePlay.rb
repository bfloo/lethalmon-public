module GamePlay
  class << self
    # Opens a code input dialog for the user to enter a string, typically used for mystery gift codes.
    #
    # @param default_code [String] The initial value to display in the input field (default: '').
    # @param max_char [Integer] The maximum number of characters allowed in the input (default: 16).
    # @yield [String] Optional block to handle the input result.
    # @return [void]
    def open_code_input(default_code = '', max_char = 16, &block)
      phrase = ext_text(61, 5)
      current_scene.call_scene(string_input_class, default_code, max_char, 'mystery_gift_icon', phrase: phrase, &block)
    end

    attr_accessor :choose_starter_class

    # Opens the UI for choosing a starter creature.
    #
    # @param list_creature [Array] The list of available creatures to choose from.
    # @return [void]
    def open_choose_starter_ui(list_pokemon)
      current_scene.call_scene(choose_starter_class, list_pokemon)
    end
  end
end
# GamePlay.open_choose_starter_ui(Randomize.randomize_all)