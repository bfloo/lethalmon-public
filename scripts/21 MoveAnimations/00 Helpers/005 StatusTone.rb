# Briefly tints a battler's sprite the color of the status the move inflicts.
#
# Mirrors the three official powder animations (Stun Spore, Sleep Powder, Poison Powder), which
# flash the target the moment the powder lands, making the effect readable before the message box
# even appears.
#
# PSDK already tints a Pokemon continuously based on its actual status (PokemonSprite::STATUS_TONE,
# a slow 4s pulse). The tones below are deliberately more vivid: the move's flash announces the
# status, and the discreet pulse reminds of it afterwards.
#
# A battler's sprite is a self-refreshing GIF: without stop_gif_animation=, the tint would be
# overwritten on the next frame. reset_tone_status does not simply clear the tint, it REAPPLIES
# whatever the Pokemon's real status tone is, so if the move actually inflicted the status, the
# color persists afterwards, handled by the engine.
#
# Compatible with ya.sprite_wave: battle_wave.frag is registered with color_process, so the tone
# set here keeps applying while the sprite ripples.

module Yuki
  module Animation
    # Animation tones per status, in the spirit of the three official powder moves.
    # Poison, sleep and paralysis values are taken as-is from Poison/Sleep Powder and Stun Spore;
    # the other three are brighter versions of PokemonSprite::STATUS_TONE.
    ANIMATION_STATUS_TONES = {
      poison: [0.78, 0.26, 0.93],    # purple, from Poison Powder
      sleep: [0, 0.94, 0.58],        # green, from Sleep Powder
      paralysis: [0.97, 0.91, 0.08], # yellow, from Stun Spore
      burn: [0.95, 0.25, 0],         # orange-red, brightened from STATUS_TONE burn (0.45, 0, 0)
      freeze: [0.4, 0.75, 1],        # light blue, brightened from STATUS_TONE freeze (0.23, 0.56, 1)
      confusion: [1, 0.5, 0.8]       # pink, no official tone; chosen to avoid clashing with the
                                      # poison purple or the paralysis yellow
    }.freeze

    module_function

    # Tints a battler for +duration+ then restores its real status tone.
    # @param duration [Float] tint duration in seconds (the official moves hold for 0.75s)
    # @param on [Symbol] :target in most cases, :user for a move that inflicts a status on itself
    # @param status [Symbol] a key of ANIMATION_STATUS_TONES
    # @param alpha [Float] intensity, 0.6 like the official moves
    # @return [Player]
    def status_tone(duration, on, status, alpha: 0.6)
      red, green, blue = ANIMATION_STATUS_TONES.fetch(status)
      return player(
        send_command_to(on, :stop_gif_animation=, true),
        send_command_to(on, :set_tone_to, red, green, blue, alpha),
        wait(duration),
        send_command_to(on, :reset_tone_status),
        send_command_to(on, :stop_gif_animation=, false)
      )
    end
  end
end
