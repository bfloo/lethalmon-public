module GamePlay
  # Scene displaying the trainer card
  class TCard < BaseCleanUpdate::FrameBalanced
    # Create the main background sprite
    def create_base_ui
      @base_ui = UI::TCard.new(@viewport, button_texts)
      @mouse_button_cancel = @base_ui.ctrl.last
    end

    # ================================================================
    # BADGES SPRITES SHENANIGANS
    # ================================================================
    BADGE_SPRITESHEET_WIDTH = 64
    # Absolute X positions of each frame
    BADGE_FRAME_POSITIONS_X = [37, 91, 145, 198, 252]
    BADGE_FRAME_Y = 29
    # Frame size in the UI
    BADGE_FRAME_SIZE = [34, 34]
    # Spacing between frames
    BADGE_FRAME_SPACING = 20
    # Manual adjustment to compensate for margins embedded in badges.png
    BADGE_CENTERING_OFFSET = [-1, 0]

    def create_badge_sprites
      @badges = []

      max_badges_to_show = [BADGE_COUNT, 5].min
      badges_to_display = (1..6).select { |n| $trainer.has_badge?(n) }.take(max_badges_to_show)

      badges_to_display.each_with_index do |badge_num, index|
        sprite = create_badge_sprite(badge_num, index)
        @badges << sprite if sprite
      end
    end

    private

    def create_badge_sprite(badge_num, position_index)
      sprite = Sprite.new(@viewport).load('tcard/badges', :interface)

      sprite_index = $trainer.badge_sprites[[$trainer.region + 1, badge_num]] || (badge_num - 1)
      configure_badge_sprite_rect(sprite, sprite_index)
      position_badge_sprite(sprite, position_index)

      sprite
    end

    def configure_badge_sprite_rect(sprite, sprite_index)
      badges_per_row = BADGE_SPRITESHEET_WIDTH / BADGE_SIZE[0]
      x_index = sprite_index % badges_per_row
      y_index = sprite_index / badges_per_row

      sprite.src_rect.set(x_index * BADGE_SIZE[0], y_index * BADGE_SIZE[1], *BADGE_SIZE)
    end

    def position_badge_sprite(sprite, index)
      # Position absolue du cadre
      frame_x = BADGE_FRAME_POSITIONS_X[index]
      frame_y = BADGE_FRAME_Y

      # Centrage
      center_offset_x = (34 - BADGE_SIZE[0]) / 2  # = 1
      center_offset_y = (34 - BADGE_SIZE[1]) / 2  # = 1

      # Position finale
      sprite_x = frame_x + center_offset_x + BADGE_CENTERING_OFFSET[0]
      sprite_y = frame_y + center_offset_y + BADGE_CENTERING_OFFSET[1]

      sprite.set_position(sprite_x, sprite_y)
    end

    # ================================================================
    # TEXTS
    # ================================================================

    # Create the texts
    def create_texts
      @texts = UI::SpriteStack.new(@viewport)
      # Show the start time
      create_start_time
      create_money
      create_name
      create_badge
      create_play_time
      create_explorations_done
      create_lifes_left
      create_pokemon_sold
      create_pokedex_caught
      create_total_steps
      create_balls_thrown
      create_pokemon_caught
      create_item_bought
    end

    # Function that returns the actual play time of the trainer
    # @return [String] playtime formated like this %02d:%02d
    def current_play_time
      time = $trainer.update_play_time
      hours = time / 3600
      minutes = (time - 3600 * hours) / 60
      format('%<hours>02d%<sep>s%<mins>02d', hours: hours, sep: text_get(25, 6), mins: minutes)
    end

    def create_start_time
      @texts.add_text(4, 4, 0, 16,
                      "#{text_get(34, 14)} #{Time.at($trainer.start_time).strftime(Localization.cjk? ? '%Y/%m/%d' : '%d/%m/%Y')}",
                      color: 33).draw_shadow = false
    end

    def create_money
      @texts.add_text(225, 4, 88, 16, "#{PFM.game_state.money}$", 2, color: 33).draw_shadow = false
    end

    def create_name
      @texts.add_text(111, 156, 96, 16, $trainer.name, 1, color: 33).draw_shadow = false
    end

    def create_badge
      @texts.add_text(123, 184, 190, 16, "#{text_get(25, 1)} #{$trainer.badge_counter}", color: 33).draw_shadow = false
    end

    def create_play_time
      @texts.add_text(123, 212, 190, 16, "#{text_get(25, 5)} #{current_play_time}", color: 33).draw_shadow = false
    end

    def create_pokedex_caught
      @texts.add_text(8, 97, 190, 16, "#{text_get(25, 39)} #{$game_variables[3]}/846", color: 33).draw_shadow = false
    end

    def create_pokemon_sold
      @texts.add_text(8, 125, 190, 16, "#{text_get(25, 38)} #{$game_variables[943]}", color: 33).draw_shadow = false
    end

    def create_explorations_done
      @texts.add_text(8, 153, 190, 16, "#{text_get(25, 35)} #{$game_variables[941]}", color: 33).draw_shadow = false
    end

    def create_total_steps
      @texts.add_text(8, 181, 190, 16, "#{text_get(25, 40)} #{$game_variables[122]}", color: 33).draw_shadow = false
    end

    def create_lifes_left
      # gv[110] = Difficulty Choice, 6 = Discovery Mode
      if $game_variables[113] == 6
        @texts.add_text(219, 97, 190, 16, "#{text_get(25, 36)} #{text_get(25, 37)}", color: 33).draw_shadow = false
      else
        @texts.add_text(219, 97, 190, 16, "#{text_get(25, 36)} #{$game_variables[112]}", color: 33).draw_shadow = false
      end
    end

    def create_balls_thrown
      @texts.add_text(219, 125, 190, 16, "#{text_get(25, 41)} #{$game_variables[123]}", color: 33).draw_shadow = false
    end

    def create_pokemon_caught
      @texts.add_text(219, 153, 190, 16, "#{text_get(25, 42)} #{$game_variables[Yuki::Var::Caught_Pokemon]}", color: 33).draw_shadow = false
    end

    def create_item_bought
      @texts.add_text(219, 181, 190, 16, "#{text_get(25, 43)} #{$game_variables[128]}", color: 33).draw_shadow = false
    end

    # ================================================================
    # OTHER GRAPHICS
    # ================================================================

    remove_const :PLAYER_COORDINATES
    # Coordinates of the player sprite
    PLAYER_COORDINATES = [108, 72]
  end
end
