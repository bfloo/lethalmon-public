
module UI
  # Button that show basic information of a Pokemon
  class TeamButton < SpriteStack
    remove_const :TextureBackgroundHeight
    TextureBackgroundHeight = 63
    def create_sprites
      # Show the background
      @background = add_sprite(13, 6, background_name)
      @background.src_rect.height = TextureBackgroundHeight
      # Show the Pokemon icon sprite
      @icon = add_sprite(30, 23, NO_INITIAL_IMAGE, type: PokemonIconSprite)
      # To hide few pixels of the icon we put the background in front of the icons
      @icon.z = @background.z - 1
      #@background.z = @icon.z + 1
      # Show the Pokemon nickname
      add_text(51, 16, 79, 16, :given_name, type: SymText, color: 9)
      # Show the Pokemon gender
      add_sprite(130, 19, NO_INITIAL_IMAGE, type: GenderSprite)
      # Show the Pokemon item hold
      @item = add_sprite(125, 35, 'team/Item', type: RealHoldSprite)
      # Show the level of the Pokemon
      add_text(36, 37, 61, 16, :level_pokemon_number, type: SymText, color: 9)
      # Show the status of the Pokemon
      add_sprite(65, 47, NO_INITIAL_IMAGE, type: PartyStatusSprite)
      # Show the HP Bar
      @hp = add_custom_sprite(create_hp_bar)
      # Show the item button
      @item_sprite = add_sprite(19, 41, 'team/But_Object', 1, 2, type: SpriteSheet)
      # Show the Pokemon item name
      @item_text = add_text(22, 42, 113, 16, :item_name, type: SymText)
      # add_text(62, 34, 56, 16, :hp_pokemon_number, 2, type: SymText, color: 9)
      # Show the HP text with Power Small Green font
      @hp_text = with_font(20) do
        add_text(67, 33 + 5, 56, 13, :hp_text, 1, type: SymText, color: 9)
      end
      # Hide item by default
      hide_item_name
    end

    # Return the background name
    # @return [String] name of the background
    def background_name
      # Only French has its own version (en, it, zh: "HP" label)
      $options.language == 'fr' ? 'team/but_partyfr' : 'team/but_partyen'
    end

    # Create the HP Bar for the pokemon
    # @return [UI::Bar]
    def create_hp_bar
      bar = UI::Bar.new(@viewport, @x + 62, @y + 33, RPG::Cache.interface('team/HPBars'), 53, 4, 0, 0, 6)
      # Define the data source of the HP Bar
      bar.data_source = :hp_rate
      return bar
    end

    # Show the hp text
    def show_hp_text
      @hp_text.visible = @hp_text.visible = true
    end

    # Hide the hp text
    def hide_hp_text
      @hp_text.visible = @hp_text.visible = false
    end
  end
end
