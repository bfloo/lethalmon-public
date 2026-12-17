module UI
  # UI displaying the Reminding move list
  class Summary_Remind < Summary_Skills

    # Set the Pokemon shown
    # @param pokemon [PFM::Pokemon]
    def data=(pokemon)
      super
      fix_nature_texts(pokemon)
    end
    private

    # Init the texts of the UI
    def init_texts
      texts = text_file_get(27)
      with_surface(117, 19, 95) do
        add_line(0, texts[3], color: 33).draw_shadow = false # Type
        add_line(1, texts[36], color: 33).draw_shadow = false # Category
        add_line(0, texts[37], dx: 1, color: 33).draw_shadow = false # Power
        add_line(1, texts[39], dx: 1, color: 33).draw_shadow = false # Accuracy
      end
      @move_info = SpriteStack.new(@viewport)
      @move_info.with_surface(114, 19, 95) do
        @move_info.add_line(0, :power_text, 2, type: SymText, color: 32, dx: 1).draw_shadow = false
        @move_info.add_line(1, :accuracy_text, 2, type: SymText, color: 32, dx: 1).draw_shadow = false
        @move_info.add_line(2, :description, type: SymMultilineText, color: 32).width = 193
        @move_info[0].x -= 6
        @move_info[1].x -= 6
        @move_info[2].draw_shadow = false
        @move_info[2].x += 3
      end
      @move_info.push(175, 21, nil, type: TypeSprite)
      @move_info.push(175, 21 + 16, nil, type: CategorySprite)
    end

    # Init the Pokemon Info
    def init_pokemon_info
      @name = add_text(7, 9, 100, 16, :given_name, 1, type: SymText, color: 33)
      @name.draw_shadow = false
      @gender = push(143, 12, nil, type: GenderSprite)
      @level_text = add_text(11, 8 + 15, 60, 16, text_get(27, 29), color: 33) # Level
      @level_text.draw_shadow = false
      add_text(14 + @level_text.real_width, 8 + 14, 95, 16, :level_text, type: SymText, color: 32).draw_shadow = false
      @icon = push(119, 20, nil, type: PokemonIconSprite)
      init_stats
    end

    # Init the stat texts
    def init_stats
      texts = text_file_get(27)
      @stat_name_texts = []
      with_surface(117, 19, 95) do
        @nature_text = add_line(0, '') # Nature
        add_line(1, texts[15], color: 33).draw_shadow = false # HP
        @stat_name_texts << add_line(2, texts[18]) # Attack
        @stat_name_texts << add_line(3, texts[20]) # Defense
        @stat_name_texts << add_line(1, texts[22], dx: 1) # Attack Spe
        @stat_name_texts << add_line(2, texts[24], dx: 1) # Defense Spe
        @stat_name_texts << add_line(3, texts[26], dx: 1) # Speed
        # --- Data part ---
        add_line(1, :hp_text, 2, type: SymText, color: 32).draw_shadow = false
        add_line(2, :atk_basis, 2, type: SymText, color: 32).draw_shadow = false
        add_line(3, :dfe_basis, 2, type: SymText, color: 32).draw_shadow = false
        add_line(1, :ats_basis, 2, type: SymText, color: 32, dx: 1).draw_shadow = false
        add_line(2, :dfs_basis, 2, type: SymText, color: 32, dx: 1).draw_shadow = false
        add_line(3, :spd_basis, 2, type: SymText, color: 32, dx: 1).draw_shadow = false
      end
    end

    # Fix the nature text with colors and the right nature name
    # @param creature [PFM::Pokemon]
    def fix_nature_texts(creature)
      @nature_text.text = replace_nature_name_in_nature_texts(creature)
      # Load the stat color according to the nature
      nature = creature.nature.partition.with_index { |_, i| i != 3 }.flatten(1)
      1.upto(5) do |i|
        color = nature[i] < 100 ? 2 : 3
        color = 33 if nature[i] == 100
        @stat_name_texts[i - 1].load_color(color)
        @stat_name_texts[i - 1].draw_shadow = false
      end
      @stat_name_texts[2].x += 1
      @stat_name_texts[3].x += 1
      @stat_name_texts[4].x += 1
    end
  end
end