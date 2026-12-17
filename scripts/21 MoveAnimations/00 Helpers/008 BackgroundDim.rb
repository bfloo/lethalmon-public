# Dims the battle background, for moves that shift the mood (e.g. Dream Eater).
#
# Like +ya.battle_screen_shake+ (001 ScreenShake.rb), this goes through an INTENTION METHOD owned
# by BattleBackground instead of the animation manipulating its sprites directly: the animation
# states what it wants, the background decides how.
#
# It only dims the background's own decor sprites, not the shared viewport, since the battlers
# live in that same viewport and would darken along with it.
#
# If interrupted before completion (KO, end of battle), the background could stay dark: always
# close a sequence with an explicit +send_command_to(:background, :dim=, 0)+, in addition to the
# fade back.
#
# This also depends on BattleBackground's internal ivar names (@main_background, @terrain_sprite,
# @move_background), the same as the screen-shake helper: a PSDK update renaming them would break
# the effect SILENTLY, because of the +next unless sprite&.bitmap+ guard.

module BattleUI
  class BattleBackground
    # Dims the decor sprites by blending them towards black.
    # @param intensity [Float] 0 = normal background, 1 = fully black
    def dim=(intensity)
      @dim_state ||= {}

      [@main_background, @terrain_sprite, @move_background].each do |sprite|
        next unless sprite&.bitmap

        # The shader is created AT RUNTIME and cached per sprite together with the one it
        # replaces: a Shader isn't Marshal-dumpable, so it can't come from animation registration.
        # The hash lives on the BattleBackground and disappears with the battle.
        state = (@dim_state[sprite] ||= { origin: sprite.shader, dim: Shader.create(:color_shader), active: false })

        if intensity <= 0
          next unless state[:active]

          sprite.shader = state[:origin]
          state[:active] = false
        else
          unless state[:active]
            sprite.shader = state[:dim]
            state[:active] = true
          end
          # The engine's color_process does mix(frag.rgb, color.rgb, color.a): a black color whose
          # alpha acts as the BLEND RATIO, the same mechanism as tone_animation.
          state[:dim].set_float_uniform('color', [0, 0, 0, intensity])
        end
      end
    end
  end
end

module Yuki
  module Animation
    module_function

    # Fades the battle background's dim intensity.
    # @param duration [Float] fade duration in seconds
    # @param from [Float] starting intensity (0 = normal background)
    # @param to [Float] ending intensity (1 = fully black; 0.5 is clearly visible)
    # @return [ScalarAnimation]
    def background_dim(duration, from, to)
      return scalar(duration, :background, :dim=, from, to)
    end
  end
end
