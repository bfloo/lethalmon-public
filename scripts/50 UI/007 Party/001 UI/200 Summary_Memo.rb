module PFM
  class Pokemon
    # Return the text of the Pokemon ID
    # @return [String]
    def id_text
      id = dex_id
      return id == 0 ? ext_text(1, 31) : format('                                                         %03d', id)
    end
  end
end

module UI
  # UI part displaying the "Memo" of the Pokemon in the Summary
  class Summary_Memo < SpriteStack

    # Define the pokemon shown by this UI
    # @param pokemon [PFM::Pokemon]
    def data=(pokemon)
      if (self.visible = !pokemon.nil?)
        super
        @invisible_if_egg.each { |sprite| sprite.visible = false } if pokemon.egg?
        fix_level_text_position
        load_text_info(pokemon)
        load_egg_groups(pokemon)
      end
    end

    def init_sprite
      create_background
      init_memo
      @text_info = create_text_info
      @text_info.draw_shadow = false
      no_egg @exp_container = push(30, 129, RPG::Cache.interface('exp_bar'))
      no_egg @exp_bar = push_sprite(create_exp_bar)
      @exp_bar.data_source = :exp_rate
      create_egg_groups
    end

    # Initialize the Memo part
    def init_memo
      texts = text_file_get(27)
      with_surface(114, 19, 95) do
        # --- Static part ---
        add_line(0, texts[2], color: 33).draw_shadow = false # Nom
        no_egg add_line(1, texts[0], color: 33).draw_shadow = false # NoPokedex
        @level_text = no_egg(add_line(1, texts[29], dx: 1, color: 33)) # Level
        @level_text.draw_shadow = false
        no_egg add_line(2, texts[3], color: 33).draw_shadow = false # Type
        no_egg add_line(3, texts[8], color: 33).draw_shadow = false # DO
        no_egg add_line(3, texts[9], dx: 1, color: 33).draw_shadow = false # Numero id
        no_egg add_line(4, texts[10], color: 33).draw_shadow = false # Pt exp
        no_egg add_line(5, texts[12], color: 33).draw_shadow = false # Next lvl
        no_egg add_line(6, text_get(23, 7), color: 33).draw_shadow = false # Objet
        # --- Data part ---
        with_font(20) { no_egg add_text(11, 124, 56, nil, ext_text(150_005, 9)) } # EXP

        # "Pikachu"
        @name = add_line(0, :name, 2, type: SymText, color: 32, dx: 1)
        @name.draw_shadow = false
        @name.x -= 6

        # ID Pokémon dans le Dex
        @id = no_egg add_line(1, :id_text, 0, type: SymText, color: 32, dx: -1)
        @id.draw_shadow = false
        @id.x -= 6

        # "N. 100"
        @level_value = no_egg(add_line(1, :level_text, 2, type: SymText, color: 32, dx: 1))
        @level_value.draw_shadow = false
        @level_value.x -= 6

        # ID Random du Pokémon
        @trainer_id_text = no_egg add_line(3, :trainer_id_text, 2, type: SymText, color: 32, dx: 1)
        @trainer_id_text.draw_shadow = false
        @trainer_id_text.x -= 6

        # Points Exp total
        @exp_text = no_egg add_line(4, :exp_text, 2, type: SymText, color: 32, dx: 1)
        @exp_text.draw_shadow = false
        @exp_text.x -= 6

        # Points Exp restants pour le niveau suivant
        @exp_remaining_text = no_egg add_line(5, :exp_remaining_text, 2, type: SymText, color: 32, dx: 1)
        @exp_remaining_text.draw_shadow = false
        @exp_remaining_text.x -= 6

        # Nom de l'objet tenu
        @item_name = no_egg add_line(6, :item_name, 2, type: SymText, color: 32, dx: 1)
        @item_name.draw_shadow = false
        @item_name.x -= 6
      end
      no_egg add_text(114, 19 + 16 * 3, 92, 16, :trainer_name, 2, type: SymText, color: 32).draw_shadow = false

      @type1_sprite = no_egg push(241, 19 + 34, nil, type: Type1Sprite)
      @type1_sprite.x -= 6
      @type2_sprite = no_egg push(275, 19 + 34, nil, type: Type2Sprite)
      @type2_sprite.x -= 6
    end

    # Load the text info
    # @param pokemon [PFM::Pokemon]
    def load_text_info(pokemon)
      return load_egg_text_info(pokemon) if pokemon.egg?

      time = Time.at(pokemon.captured_at)
      time_egg = pokemon.egg_at ? Time.at(pokemon.egg_at) : time
      hash = {
        '[VAR NUM2(0007)]' => time_egg.strftime('%d'),
        '[VAR NUM2(0006)]' => time_egg.strftime('%m'),
        '[VAR NUM2(0005)]' => time_egg.strftime('%Y'),
        '[VAR LOCATION(0008)]' => pokemon.egg_zone_name,
        '[VAR 0105(0008)]' => pokemon.egg_zone_name,
        '[VAR NUM3(0003)]' => pokemon.captured_level.to_s,
        '[VAR NUM2(0002)]' => time.strftime('%d'),
        '[VAR NUM2(0001)]' => time.strftime('%m'),
        '[VAR NUM2(0000)]' => time.strftime('%Y'),
        '[VAR LOCATION(0004)]' => pokemon.captured_zone_name,
        '[VAR 0105(0004)]' => pokemon.captured_zone_name
      }

      mem = pokemon.memo_text || []
      text = parse_text(mem[0] || 28, mem[1] || 25, hash).gsub(/([0-9.]) ([a-z]+ *)\:(?!.*[0-9.] [a-z]+ *:)/i, "\\1 \n\\2:")
      text.gsub!('Level', "\nLevel") if $options.language == 'en'
      @text_info.multiline_text = text
      @id.load_color(pokemon.send(:dex_id) == 0 ? 2 : 32)
    end

    def create_text_info
      add_text(15, 138, 290, 16, '', color: 33)
    end

    def create_egg_groups
      add_text(15, 171, 116, 16, :load_egg_groups, type: SymText, color: 33).draw_shadow = false
    end

    def load_egg_groups(pokemon)
      pokemon.load_egg_groups
    end
  end
end

module PFM
  class Pokemon
    # Return the egg groups text for this Pokemon
    # @return [String]
    def load_egg_groups
      ext_text(72, 15) + PFM::Pokemon.send(:data_creature, db_symbol).forms[0].breed_groups
        .uniq
        .map { |n| ext_text(72, n - 1) }
        .join(', ')
    end
  end
end