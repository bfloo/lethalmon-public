module GamePlay
  class Evolve < BaseCleanUpdate::FrameBalanced
    # Passe en ME au lieu de BGM pour la musique de félicitations d'évolution
    def evolution_last_step
      @message_window.stay_visible = false
      $game_system.me_play(Configs.sounds.evolved_bgm)
      $game_system.cry_play(@clone.id, form: @clone.form)
      display_message(parse_text(31, 2, ::PFM::Text::PKNICK[0] => @pokemon.given_name,
                                        ::PFM::Text::PKNAME[1] => @clone.name))
    end
  end
end