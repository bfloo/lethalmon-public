module GamePlay
  # Class that display the Party Menu interface and manage user inputs
  #
  # This class has several modes
  #   - :map => Used to select a Pokemon in order to perform stuff
  #   - :menu => The normal mode when opening this interface from the menu
  #   - :battle => Select a Pokemon to send to battle
  #   - :item => Select a Pokemon in order to use an item on it (require extend data : hash)
  #   - :hold => Give an item to the Pokemon (requires extend data : item_id)
  #   - :select => Select a number of Pokemon for a temporary team.
  #     (Number defined by $game_variables[6] and possible list of excluded Pokemon requires extend data : array)
  #
  # This class can also show an other party than the player party,
  # the party paramter is an array of Pokemon upto 6 Pokemon
  class Party_Menu < BaseCleanUpdate::FrameBalanced
    remove_const :FRAME_HEIGHT
    FRAME_HEIGHT = 221
    include PartyMenuMixin
    # Create the base UI
    def create_base_ui
      @base_ui = UI::OptionsUI.new(@viewport, button_texts)
      auto_adjust_button
    end

    # Create the frame sprites
    def create_frames
      # @type [Sprite]
      @black_frame = Sprite.new(@viewport)
      # Scene frame
      # @type [Sprite]

      @frame = Sprite.new(@viewport).set_bitmap('options/frame_load', :interface)
      @text = UI::SpriteStack.new(@viewport)
      @text.add_text(239, 5, 0, 16, text_get(65, 1), 1, 1, color: 32)
    end

    # Function that update the team button when extend_data is correct
    def extend_data_button_update
      puts "extend data button update"
      apt_detect = @extend_data.open_skill_learn || @extend_data.stone_evolve
      @team_buttons.each do |btn|
        btn.show_item_name
        v = @extend_data.on_creature_choice(btn.data, self)
        c = ON_POKEMON_CHOICE_COLOR_MAPPING[v]
        if apt_detect
          puts "apt_detect"
          btn.hide_hp_text
          message_id = ON_POKEMON_CHOICE_MESSAGE_MAPPING[v]
        else
          puts "else"
          message_id = (v ? 140 : 141)
        end
        btn.item_text.load_color(c).text = parse_text(22, message_id)
      end
    end

    # Hide the item name
    def hide_hp_text
      @team_buttons.each(&:hide_hp_text)
    end
  end
end