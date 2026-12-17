module GamePlay
  class Hall_of_Fame
    private

    def p3_resolver_anim_3
      return {
        text_from_opacity: 0,
        text_to_opacity: 255,
        text: @league_champ_box.text,
        text2: @trainer_infos_box.name,
        text3: @trainer_infos_box.difficulty_text,
        text4: @trainer_infos_box.play_time
      }
    end
  end
end
