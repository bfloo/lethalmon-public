module BattleUI
  # Object that show the Battle Bar of a Pokemon in Battle
  # @note Since .25 InfoBar completely ignore bank & position info about Pokemon to make thing easier regarding positionning
  class InfoBar < UI::SpriteStack
    remove_const :HP_BAR_INFO
    HP_BAR_INFO = [92, 4, 0, 0, 6] # bw, bh, bx, by, nb_states

    def hp_background_coordinates
      return [0, 12] if enemy_boss?

      return enemy? ? [8, 14] : [32, 14]
    end

    def hp_bar_coordinates
      return [x + 15, y + 13] if enemy_boss?

      return enemy? ? [x + 19, y + 15] : [x + 43, y + 15]
    end

    def create_exp
      return if enemy?
      return if scene.battle_info.vs_type != 1

      add_sprite(36, 33, 'battle/battlebar_exp')
      # @type [UI::Bar]
      @exp_bar = push_sprite Bar.new(@viewport, 37, 34, RPG::Cache.interface('battle/bars_exp'), *EXP_BAR_INFO)
      @exp_bar.data_source = :exp_rate
    end

    def create_hp
      @hp_background = add_sprite(*hp_background_coordinates, enemy? ? 'battle/enemy_battlebar_' : 'battle/battlebar_')
      # @type [UI::Bar]
      # Texture depends on the color-blind "Barre de PV" option (scripts/12 Options/103 Colorblind_Palettes.rb)
      @hp_bar = push_sprite Bar.new(@viewport, *hp_bar_coordinates, ColorblindPalettes.hp_bar_texture, *HP_BAR_INFO)
      @hp_bar.data_source = :hp_rate
      with_font(20) do
      @hp_text = add_text(94, 22, 0, 10, enemy? ? :void_string : :hp_text, type: SymText, color: 10)
      end
    end

  end
end