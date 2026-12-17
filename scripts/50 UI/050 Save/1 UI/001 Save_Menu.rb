module UI
  class SaveSign < SpriteStack
    remove_const(:SAVE_INDEX_MESSAGE)
    SAVE_INDEX_MESSAGE = '%s %d'.freeze

    # Animate the cursor when moving
    def animate_cursor
      @cursor.visible = true
      ya = Yuki::Animation
      @animation = ya.timed_loop_animation(2, [
        ya.wait(1),
        ya.send_command_to(@cursor, :sy=, 0),
        ya.wait(1),
        ya.send_command_to(@cursor, :sy=, 1)
      ]).start
    end

    private

    def show_new_game
      @swap_sprites.each { |sp| sp.visible = false }
      @background.load('load/new/box_new', :interface)
      @cursor.load('load/new/cursor_corrupted_new', :interface)
      @new_corrupted_text.text = ext_text(9000, 0)
    end

    def show_data(value)
      show_swap_sprites
      setup_background_and_cursor
      set_save_text
      @new_corrupted_text.visible = false
      show_save_data(value)
    end

    def show_save_data(value)
      load_player_sprite(value)
      backup_game_state(value)
      set_player_info(value)
      #set_pokemon_sprites(value)
      set_difficulty(value)
    ensure
      restore_game_state
    end

    def create_cursor
      @cursor = add_sprite(0, 0, NO_INITIAL_IMAGE, 1, 2, type: SpriteSheet)
    end

    def create_pokemon_sprites
      #@pokemon_boxes = []
      #@pokemon_sprites = []

      #6.times do |i|
      #  x = fix_x + 42 + i * 37
      #  y = 162

        # Boîte derrière
      #  box = add_and_swap_sprite(x, y, NO_INITIAL_IMAGE, 2, 1, type: SpriteSheet)
      #  box.load('load/new/box', :interface) # Même ressource que player_sprite
      #  box.set_origin(box.width / 2, box.height)
      #  @pokemon_boxes << box

        # Sprite Pokémon (centré dans la boîte)
      #  sprite = add_and_swap_sprite(x, y - 20, NO_INITIAL_IMAGE, type: PokemonIconSprite)
      #  sprite.set_origin(sprite.width / 2, sprite.height)
      #  @pokemon_sprites << sprite
      #end
    end

    def set_pokemon_sprites(value)
      @pokemon_sprites.each_with_index do |sprite, index|
        creature = value.actors[index]
        sprite.data = creature
        # Changer la frame de la box selon présence ou non
        @pokemon_boxes[index].src_rect.set(creature ? 36 : 0, 0, 36, 36)
      end
    end

    def create_player_sprite
      @box_player = add_and_swap_sprite(105, fix_y2 + 100, NO_INITIAL_IMAGE)
      @player_sprite = add_and_swap_sprite(88, fix_y2 + 96, NO_INITIAL_IMAGE, 4, 4, type: SpriteSheet)
    end

    def create_player_name
      @player_name = add_and_swap_text(88, fix_y2 + 104, 0, 14, '', 1, 0, color: info_sub_color)
    end

    def create_save_text
      @save_text = add_and_swap_text(fix_x + 33, fix_y2 + 40, 0, 16, '', 0, 0, color: info_color)
      @new_corrupted_text = add_text(0, fix_y2 + 62, 320, 20, '', 1, 1, color: info_sub_color)
    end

    #def create_save_info_text
    #  @location_text = add_and_swap_text(fix_x + 23 + 216, 40, 0, 16, '', 2, 0, color: info_sub_color)

    #  @badge_text  = add_and_swap_text(fix_x + 10 + 91, fix_y + 35, 0, 16, text_get(25, 1), 0, 0, color: info_color)
    #  @badge_value = add_and_swap_text(fix_x + 23 + 216, fix_y + 35, 0, 16, '', 2, 0, color: info_sub_color)

    #  @pokedex_text  = add_and_swap_text(fix_x + 10 + 91, fix_y + 51, 0, 16, text_get(25, 3), 0, 0, color: info_color)
    #  @pokedex_value = add_and_swap_text(fix_x + 23 + 216, fix_y + 51, 0, 16, '', 2, 0, color: info_sub_color)

    #  @time_text  = add_and_swap_text(fix_x + 10 + 91, fix_y + 67, 0, 16, text_get(25, 5), 0, 0, color: info_color)
    #  @time_value = add_and_swap_text(fix_x + 23 + 216, fix_y + 67, 0, 16, '', 2, 0, color: info_sub_color)

    #  @difficulty_label = add_and_swap_text(55, 168, 55, 16, text_get(25, 22), 0, 0, color: info_color)
    #  @difficulty_text  = add_and_swap_text(57 + @difficulty_label.width, 168, 0, 16, '', 0, 1, color: info_sub_color)
    #end

    def create_save_info_text
      @location_text = add_and_swap_text(fix_x + 23 + 216, fix_y2 + 40, 0, 16, '', 2, 1, color: info_sub_color)

      @badge_text  = add_and_swap_text(fix_x + 10 + 91, fix_y + 35, 0, 16, text_get(25, 1), 0, 0, color: info_color)
      @badge_value = add_and_swap_text(fix_x + 23 + 216, fix_y + 35, 0, 16, '', 2, 1, color: info_sub_color)

      #@pokedex_text  = add_and_swap_text(fix_x + 10 + 91, fix_y + 51, 0, 16, text_get(25, 3), 0, 0, color: info_color)
      #@pokedex_value = add_and_swap_text(fix_x + 23 + 216, fix_y + 51, 0, 16, '', 2, 0, color: info_sub_color)

      @time_text  = add_and_swap_text(fix_x + 10 + 91, fix_y + 51, 0, 16, text_get(25, 5), 0, 0, color: info_color)
      @time_value = add_and_swap_text(fix_x + 23 + 216, fix_y + 51, 0, 16, '', 2, 1, color: info_sub_color)

      @difficulty_label = add_and_swap_text(fix_x + 10 + 91, fix_y + 67, 0, 16, text_get(25, 22), 0, 0, color: info_color)
      @difficulty_text  = add_and_swap_text(fix_x + 23 + 216, fix_y + 67, 0, 16, '', 2, 1, color: info_sub_color)

      #@difficulty_label = add_and_swap_text(55, 168, 55, 16, text_get(25, 22), 0, 0, color: info_color)
      #@difficulty_text  = add_and_swap_text(57 + @difficulty_label.width, 168, 0, 16, '', 0, 1, color: info_sub_color)
    end

    def fix_x; 25; end
    #def fix_y; 32; end
    def fix_y; 70; end
    def fix_y2; 40; end
    def info_sub_color; 32; end
    def info_color; 33; end
    def base_x; 0; end
    #def base_y; 10; end
    def base_y; 0; end
    def spacing_x; 260; end
    def spacing_y; 0; end


    def show_swap_sprites
      @swap_sprites.each { |sp| sp.visible = true }
    end

    def setup_background_and_cursor
      @background.load('load/new/box_main2', :interface)
      @box_player.load('load/new/box', :interface)
      @box_player.set_origin(@box_player.width / 2, @box_player.height)
      @box_player.src_rect.set(36, 0, 36, 36)
      @cursor.load('load/new/cursor_main', :interface)
    end

    def set_save_text
      @save_text.text = format(save_index_message, text_get(25, 31), @save_index)
    end

    def load_player_sprite(value)
      @player_sprite.load(value.game_player.character_name, :character)
      @player_sprite.set_origin(@player_sprite.width / 2, @player_sprite.height)
    end

    def backup_game_state(value)
      $game_actors = value.game_actors
      $game_variables = value.game_variables
    end

    def restore_game_state
      $game_actors = PFM.game_state&.game_actors
      $game_variables = PFM.game_state&.game_variables
    end

    def set_player_info(value)
      @location_text.text = PFM::Text.parse_string_for_messages(value.env.current_zone_name)
      @player_name.text = value.trainer.name.upcase
      @badge_value&.text = value.trainer.badge_counter.to_s
      @pokedex_value&.text = value.pokedex.creature_seen.to_s
      @time_value&.text = value.trainer.play_time_text
    end

    def set_difficulty(value)
      return unless value

      @difficulty_text.text = GlobalHallOfFame.difficulty_text(
        GlobalHallOfFame.difficulty_mode(value.game_switches, value.game_variables)
      )
    end

    def add_and_swap_sprite(*args, **kwargs)
      sprite = add_sprite(*args, **kwargs)
      @swap_sprites << sprite
      sprite
    end

    def add_and_swap_text(*args, **kwargs)
      text = add_text(*args, **kwargs)
      @swap_sprites << text
      text
    end
  end
end
