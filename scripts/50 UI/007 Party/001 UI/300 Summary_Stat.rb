module UI
  # UI part displaying the Stats of a Pokemon in the Summary
  class Summary_Stat < SpriteStack
    def init_ability
      ability_text = add_text(15, 138, 100, 16, "#{text_get(33, 142)}: ", color:33)
      ability_text.draw_shadow =  false
      @ability_name = add_text(15 + ability_text.real_width, 138, 294, 16, :ability_name, type: SymText, color: 32)
      @ability_name.draw_shadow = false
      @ability_descr = add_text(15, 138 + 16, 294, 16, :ability_descr, type: SymMultilineText, color: 33)
      @ability_descr.draw_shadow = false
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
    end

    def create_hp_bg
      add_sprite(11, 126, RPG::Cache.interface(menu_pokemon_hp), rect: Rect.new(0, 0, 67, 6))
    end

    def menu_pokemon_hp
      # Only French has its own version (en, it, zh: "HP" label)
      $options.language == 'fr' ? 'menu_pokemon_hpfr' : 'menu_pokemon_hp'
    end

    # Create the HP Bar for the pokemon Copy/Paste from Menu_Party
    # @return [UI::Bar]
    def create_hp_bar
      bar = Bar.new(@viewport, 25, 127, RPG::Cache.interface('team/HPBars'), 52, 4, 0, 0, 6)
      # Define the data source of the HP Bar
      bar.data_source = :hp_rate
      return bar
    end

    # Init the stat texts
    def init_stats
      @stat_name_texts = []
      texts = text_file_get(27)
      with_surface(114, 19, 95) do
        # --- Static part ---
        @nature_text = add_line(0, '', color: 33)
        @nature_text.draw_shadow = false # Nature
        add_line(1, texts[15], color: 33).draw_shadow = false # HP
        @stat_name_texts << add_line(2, texts[18]) # Attack
        @stat_name_texts << add_line(3, texts[20]) # Defense
        @stat_name_texts << add_line(4, texts[22]) # Attack Spe
        @stat_name_texts << add_line(5, texts[24]) # Defense Spe
        @stat_name_texts << add_line(6, texts[26]) # Speed
        #@stat_name_texts.draw_shadow = false
        # --- Data part ---
        add_line(1, :hp_text, 2, type: SymText, color: 32).draw_shadow = false
        add_line(2, :atk_basis, 2, type: SymText, color: 32).draw_shadow = false
        add_line(3, :dfe_basis, 2, type: SymText, color: 32).draw_shadow = false
        add_line(4, :ats_basis, 2, type: SymText, color: 32).draw_shadow = false
        add_line(5, :dfs_basis, 2, type: SymText, color: 32).draw_shadow = false
        add_line(6, :spd_basis, 2, type: SymText, color: 32).draw_shadow = false
      end
      init_ev_iv
    end

    # Init the ev/iv texts
    def init_ev_iv
      offset = 102
      # --- EV part ---
      if SHOW_EV
        with_surface(114 + offset, 19, 95) do
          add_line(1, :ev_hp_text, type: SymText, color: 33).draw_shadow = false
          add_line(2, :ev_atk_text, type: SymText, color: 33).draw_shadow = false
          add_line(3, :ev_dfe_text, type: SymText, color: 33).draw_shadow = false
          add_line(4, :ev_ats_text, type: SymText, color: 33).draw_shadow = false
          add_line(5, :ev_dfs_text, type: SymText, color: 33).draw_shadow = false
          add_line(6, :ev_spd_text, type: SymText, color: 33).draw_shadow = false
        end
        offset += 44
      end
      # --- IV part ---
      if SHOW_IV
        with_surface(114 + offset, 19, 95) do
          add_line(1, :iv_hp_text, type: SymText, color: 33).draw_shadow = false
          add_line(2, :iv_atk_text, type: SymText, color: 33).draw_shadow = false
          add_line(3, :iv_dfe_text, type: SymText, color: 33).draw_shadow = false
          add_line(4, :iv_ats_text, type: SymText, color: 33).draw_shadow = false
          add_line(5, :iv_dfs_text, type: SymText, color: 33).draw_shadow = false
          add_line(6, :iv_spd_text, type: SymText, color: 33).draw_shadow = false
        end
      end
    end
  end
end