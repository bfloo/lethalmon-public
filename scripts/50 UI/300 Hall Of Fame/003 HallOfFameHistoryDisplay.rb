module GamePlay
  module HallOfFameHistory
    private

    def setup_hall_of_fame_history_final
      @animation_state = 3
      @anim_count = 0
      @parallel_update = false
      hide_hall_of_fame_intermediate_phase_elements
      setup_hall_of_fame_final_phase_elements
      apply_hall_of_fame_history_trainer_battler(@hall_of_fame_history_selected_victory)
      apply_hall_of_fame_history_texts(show_entry_date: true)
    end

    def hide_hall_of_fame_intermediate_phase_elements
      @type_background&.type_backgrounds&.each { |sprite| sprite.visible = false }
      @type_background&.type_foregrounds&.each { |sprite| sprite.visible = false }
      @pkm_battler_stack&.battlebacks&.each { |sprite| sprite.visible = false }
      @pkm_battler_stack&.battlefronts&.each { |sprite| sprite.visible = false }
      @pkm_battler_stack&.withcolorbacks&.each { |sprite| sprite.visible = false }
      @pkm_text_boxes&.each { |box| box.visible = false }
      @congrats_text_boxes&.each { |box| box.visible = false }
      @graveyard_stack&.sprites&.each { |sprite| sprite.visible = false }
      @graveyard_stack&.text_boxes&.each { |box| box.visible = false }
    end

    def setup_hall_of_fame_final_phase_elements
      @ball.opacity = 255 if @ball

      if @party_battler
        @party_battler.trainer_battler.set_position(@party_battler.trainer_battler.x, UI::Hall_of_Fame::Party_Battler_Stack::Y_TRAINER)
        @party_battler.pokemon_arr.each_with_index do |sprite, index|
          sprite.set_position(
            UI::Hall_of_Fame::Party_Battler_Stack::X_PARTY[index],
            UI::Hall_of_Fame::Party_Battler_Stack::Y_PARTY[index / 2]
          )
        end
      end

      if @league_champ_box
        @league_champ_box.y = @league_champ_box.y_final
        @league_champ_box.text.opacity = 255
      end

      if @trainer_infos_box
        @trainer_infos_box.y = @trainer_infos_box.y_final
        @trainer_infos_box.name.opacity = 255
        @trainer_infos_box.id_no&.opacity = 255
        @trainer_infos_box.difficulty_text&.opacity = 255
        @trainer_infos_box.play_time.opacity = 255
      end
    end

    def apply_hall_of_fame_history_trainer_battler(victory)
      return unless @party_battler&.trainer_battler

      filename = HallOfFameHistory.entry_value(victory, :trainer_battler)
      filename = 'tcard/player_m' if filename.nil? || filename.empty?

      @party_battler.trainer_battler.set_bitmap(filename, :interface)
    end

    def apply_hall_of_fame_history_team(team)
      return unless @party_battler

      ensure_hall_of_fame_party_capacity(6)
      @party_battler.pokemon_arr.each_with_index do |sprite, index|
        sprite.set_position(
          UI::Hall_of_Fame::Party_Battler_Stack::X_PARTY[index],
          UI::Hall_of_Fame::Party_Battler_Stack::Y_PARTY[index / 2]
        )
        sprite.data = team[index]
      end
    end

    def ensure_hall_of_fame_party_capacity(size)
      while @party_battler.pokemon_arr.size < size
        index = @party_battler.pokemon_arr.size
        sprite = @party_battler.add_sprite(
          UI::Hall_of_Fame::Party_Battler_Stack::X_PARTY[index],
          UI::Hall_of_Fame::Party_Battler_Stack::Y_PARTY[index / 2],
          nil,
          type: UI::PokemonFaceSprite
        )
        @party_battler.pokemon_arr << sprite
      end
    end

    def apply_hall_of_fame_history_texts(show_entry_date: false)
      victory = @hall_of_fame_history_selected_victory
      return unless victory

      if show_entry_date && @league_champ_box
        @league_champ_box.text.text = format_hall_of_fame_history_entry_date(HallOfFameHistory.entry_value(victory, :entry_date))
      end

      trainer_name = HallOfFameHistory.entry_value(victory, :trainer_name)
      trainer_name = $trainer.name if trainer_name.nil? || trainer_name.to_s.empty?
      @trainer_infos_box.name.text = trainer_name.to_s if @trainer_infos_box&.name

      play_time = HallOfFameHistory.entry_value(victory, :play_time)
      @trainer_infos_box.play_time.text = play_time.to_s if play_time && @trainer_infos_box

      game_mod = HallOfFameHistory.entry_value(victory, :game_mod)
      @trainer_infos_box.difficulty_text.text = hall_of_fame_history_difficulty_text(game_mod) if @trainer_infos_box.difficulty_text
    end
  end
end
