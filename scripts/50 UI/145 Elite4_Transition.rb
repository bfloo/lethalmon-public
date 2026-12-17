module Battle
  class Visual
    module Transition
      # Elite 4 transition with mirrored player portrait
      class E4GymLeader < DPPGymLeader

        # === TOP BAR -- ENEMY ===
        BAR_START_X           = 320
        BAR_Y                 = 16
        VS_X                  = 160
        VS_Y                  = 112
        MUGSHOT_FINAL_X       = 220
        MUGSHOT_PRE_FINAL_X   = 200
        TEXT_OFFSET_Y         = 36

        # === BOT BAR -- PLAYER ===
        PLAYER_BAR_START_X         = -896
        PLAYER_BAR_Y               = 136
        PLAYER_MUGSHOT_START_X     = -100
        PLAYER_MUGSHOT_FINAL_X     = 0
        PLAYER_MUGSHOT_PRE_FINAL_X = 20
        PLAYER_TEXT_FINAL_X        = 120
        PLAYER_TEXT_OFFSET_Y       = 36

        private

        # Get the player name
        # @return [String]
        def player_name
          $game_actors[1].name rescue 'Joueur'
        end

        # Function that creates all the sprites
        def create_all_sprites
          super
          create_player_sprites
          Graphics.sort_z
        end

        # Function that creates the top sprite
        def create_top_sprite
          @bar = Sprite.new(@viewport)
          @bar.load(resource_name('vs_bar/bar_dpp'), :battleback)
          @bar.set_position(BAR_START_X, BAR_Y)

          @player_bar = Sprite.new(@viewport)
          @player_bar.load('vs_bar/bar_dpp', :battleback)
          @player_bar.mirror = true
          @player_bar.set_position(PLAYER_BAR_START_X, PLAYER_BAR_Y)

          @to_dispose << @screenshot_sprite << @bar << @player_bar
        end

        # Function that creates the player mugshot and name sprites
        def create_player_sprites
          @player_mugshot = Sprite.new(@viewport)
          @player_mugshot.load(resource_name('vs_bar/mugshot_player'), :battleback)
          @player_mugshot.set_position(PLAYER_MUGSHOT_START_X, PLAYER_BAR_Y)
          @player_mugshot.shader = Shader.create(:color_shader)
          @player_mugshot.shader.set_float_uniform('color', [0, 0, 0, 0.8])

          @player_mugshot_text = Text.new(
            0, @viewport,
            -1, PLAYER_BAR_Y + PLAYER_TEXT_OFFSET_Y,
            0, 16,
            player_name,
            2, nil, 10
          )

          @to_dispose << @player_mugshot << @player_mugshot_text
        end

        def create_vs_full_sprite
          @vs_full = create_vs_sprite('vs_bar/vs_white', [VS_X, VS_Y], 1)
          @to_dispose << @vs_full
        end

        def create_vs_zoom_sprite
          @vs_zoom = create_vs_sprite('vs_bar/vs_white', [VS_X, VS_Y], 1)
          @to_dispose << @vs_zoom
        end

        # Function that creates the Yuki::Animation related to the pre transition
        def create_pre_transition_animation
          ya = Yuki::Animation
          return ya.player(
            ya.send_command_to(@viewport.color, :set, 0, 0, 0, 0),
            ya.parallel(
              ya.move(0.25, @bar,        BAR_START_X,        BAR_Y,        0,    BAR_Y),
              ya.move(0.25, @player_bar, PLAYER_BAR_START_X, PLAYER_BAR_Y, -256, PLAYER_BAR_Y)
            ),
            create_fade_in_animation,
            ya.send_command_to(@viewport.color, :set, 0, 0, 0, 255),
            ya.send_command_to(self, :dispose)
          )
        end

        # Function that creates the fade in animation
        def create_fade_in_animation
          ya = Yuki::Animation
          return ya.parallel(
            ya.wait(4),
            create_bar_loop_animation,
            create_player_bar_loop_animation,
            create_screenshot_shadow_animation,
            create_vs_zoom_animation,
            create_pre_transition_fade_out_animation
          )
        end

        def create_bar_loop_animation
          ya = Yuki::Animation
          return ya.timed_loop_animation(0.25, [ya.move(0.25, @bar, 0, BAR_Y, -256, BAR_Y)])
        end

        def create_player_bar_loop_animation
          ya = Yuki::Animation
          return ya.timed_loop_animation(0.25, [ya.move(0.25, @player_bar, -256, PLAYER_BAR_Y, 0, PLAYER_BAR_Y)])
        end

        def create_vs_zoom_animation
          ya = Yuki::Animation
          enemy_text_y = BAR_Y + TEXT_OFFSET_Y
          return ya.player(
            ya.wait(0.5),
            ya.send_command_to(@vs_zoom, :visible=, true),
            ya.scalar(0.15, @vs_zoom, :zoom=, 2, 1),
            ya.scalar(0.15, @vs_zoom, :zoom=, 2, 1),
            ya.scalar(0.15, @vs_zoom, :zoom=, 2, 1),
            ya.send_command_to(@vs_zoom, :visible=, false),
            ya.send_command_to(@vs_full, :visible=, true),
            ya.parallel(
              ya.player(
                ya.move(0.4,  @mugshot,      BAR_START_X,          BAR_Y,        MUGSHOT_PRE_FINAL_X,        BAR_Y),
                ya.move(0.15, @mugshot,      MUGSHOT_PRE_FINAL_X,  BAR_Y,        MUGSHOT_FINAL_X,            BAR_Y),
                ya.move_discreet(0.35, @mugshot_text, BAR_START_X, enemy_text_y, MUGSHOT_FINAL_X, enemy_text_y)
              ),
              ya.player(
                ya.move(0.4,  @player_mugshot, PLAYER_MUGSHOT_START_X,     PLAYER_BAR_Y, PLAYER_MUGSHOT_PRE_FINAL_X, PLAYER_BAR_Y),
                ya.move(0.15, @player_mugshot, PLAYER_MUGSHOT_PRE_FINAL_X, PLAYER_BAR_Y, PLAYER_MUGSHOT_FINAL_X,     PLAYER_BAR_Y),
                ya.move_discreet(0.35, @player_mugshot_text, 0, @player_mugshot_text.y, PLAYER_TEXT_FINAL_X, @player_mugshot_text.y)
              )
            )
          )
        end

        def make_screenshot_shadow
          @screenshot_sprite.shader = Shader.create(:color_shader)
          @screenshot_sprite.shader.set_float_uniform('color', [0, 0, 0, 0.5])
          @mugshot.shader.set_float_uniform('color',        [0, 0, 0, 0.0])
          @player_mugshot.shader.set_float_uniform('color', [0, 0, 0, 0.0])
          @viewport.flash(Color.new(255, 255, 255), 20)
        end
      end
    end

    TRAINER_TRANSITIONS[80] = Transition::E4GymLeader
  end
end