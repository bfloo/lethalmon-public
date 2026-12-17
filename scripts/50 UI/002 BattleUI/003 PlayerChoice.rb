module BattleUI
  class PlayerChoice < GenericChoice
    include UI
    include PlayerChoiceAbstraction
    # Coordinate of each buttons (atk, sac, pokémon, fuite)
    remove_const :BUTTON_COORDINATE
    BUTTON_COORDINATE = [[0, 206], [83, 206], [166, 206], [249, 206]]
    def update_button_opacity
      buttons.each_with_index { |button, index| button.opacity = index == @index ? 255 : 100 }
    end
    # Validate the player choice
    def validate
      bounce_button
      case @index
      when 0
        success = choice_attack
      when 1
        success = choice_bag
      when 2
        success = choice_pokemon
      when 3
        success = choice_flee
      else
        return
      end
      return show_flee_choice_failure unless success

      $game_system.se_play($data_system.decision_se)
    end

    # Update the index if a key was pressed
    def update_key_index
      if Input.trigger?(:LEFT)
        if @index == 0
          @index = (@index + 3).clamp(0, 3)
        else
          @index = (@index - 1).clamp(0, 3)
        end

      elsif Input.trigger?(:RIGHT)
        if @index == 3
          @index = (@index - 3).clamp(0, 3)
        else
          @index = (@index + 1).clamp(0, 3)
        end
      end
    end

    class SubChoice < UI::SpriteStack
      # Coordonné du bouton "Last Item"
      def create_special_buttons
        @last_item_button = add_sprite(4, 183, NO_INITIAL_IMAGE, :last_item, type: SpecialButton)
      end
      # Action triggered when pressing A
      def action_a
        return unless @scene.can_display_message_be_called?

        item = $bag.last_battle_item
        if item.id == 0 || !$bag.contain_item?(item.db_symbol)
          play_buzzer_se
          return
        end
        item_wrapper = PFM::ItemDescriptor.actions(item.id)
        if item_wrapper.chen && item_wrapper.item.is_a?(Studio::FleeingItem)
          play_buzzer_se
          @scene.message_window.wait_input = true
          @scene.display_message(parse_text(22, 43))
          return
        end
        play_decision_se
        @choice.use_item(item)
        @item_info.hide
        @scene.visual.hide_info_bars(bank: 0) unless @bar_visibility
        @choice.show
      end
    end
    # Element showing a special button
    class SpecialButton < UI::SpriteStack
      alias data= void
      def refresh
        return unless @type == :last_item
        @last_item_icon.data = $bag.last_battle_item.db_symbol
        return @last_item_icon.opacity = 0 if $bag.last_battle_item.db_symbol == :__undef__
        @last_item_icon.opacity =  !$bag.contain_item?($bag.last_battle_item.id) ? 155 : 255
      end


      private

      def create_sprites
        # TODO: separate in methods
        add_background('battle/button_x')
        add_sprite(0, -25, 'battle/button_h')
        add_sprite(25, -22, NO_INITIAL_IMAGE, :SELECT, type: Android.android_ui_shortcut)
        #@text = add_text(23, 4, 0, 16, nil.to_s, color: 10)
        add_sprite(25, 3, NO_INITIAL_IMAGE, :X, type: Android.android_ui_shortcut)
        @last_item_icon = add_sprite(-2, -4, NO_INITIAL_IMAGE, type: UI::ItemSprite)
      end
    end

    # Remembers the player's last root choice (Attaque/Sac/Pokémon/Fuite) per Pokémon
    # actif, pour que spammer A rejoue le même choix qu'au tour précédent au lieu
    # de toujours retomber sur "Attaque" (index 0).
    module ChoiceMemory
      # Reposition le curseur sur le dernier choix mémorisé pour le Pokémon actif
      def reset
        super
        remembered = last_root_choices[current_pokemon]
        return unless remembered && remembered != @index

        @index = remembered
        update_cursor(true)
      end

      # Mémorise le choix une fois validé avec succès (même logique que
      # SkillChoice#@last_indexes : on retient le choix optimiste, sans attendre
      # la confirmation d'un éventuel sous-écran)
      def validate
        super
        return unless @result && @result != :cancel

        last_root_choices[current_pokemon] = @index
      end

      # Oublie le choix racine mémorisé pour ce Pokémon (typiquement quand il
      # quitte le terrain : on ne veut pas qu'il reparte sur ce qu'il faisait
      # avant de switcher)
      # @param pokemon [PFM::PokemonBattler]
      def forget_root_choice(pokemon)
        last_root_choices.delete(pokemon)
      end

      private

      # @return [Hash{ PFM::PokemonBattler => Integer }]
      def last_root_choices
        @last_root_choices ||= {}
      end

      # @return [PFM::PokemonBattler] Pokémon currently making the choice
      def current_pokemon
        scene.logic.battler(0, scene.player_actions.size)
      end
    end

    prepend ChoiceMemory

    # UI showing the info about the last used item (visuel battle/last_item_box)
    # Doit rouvrir BattleUI::PlayerChoice::ItemInfo (classe imbriquée instanciée par
    # SubChoice), pas BattleUI::ItemInfo qui ne serait jamais utilisée.
    class ItemInfo < UI::SpriteStack
      private

      def create_sprites
        @background = add_background('battle/background')
        @item_box = add_sprite(0, 61, 'battle/last_item_box')
        @y = 61
        @item_name = add_text(14, 13, 0, 16, :exact_name, color: 0, type: UI::SymText)
        @item_icon = add_sprite(240, 2, NO_INITIAL_IMAGE, type: UI::ItemSprite)
        @remaining = add_text(287, 13, 0, 16, nil.to_s, 0)
        @description = add_text(14, 34, 284, 16, :descr, color: 0, type: UI::SymMultilineText)
        @use_text = add_text(151, 88, 0, 16, text_get(22, 0), color: 0)
        @icon = add_sprite(129, 88, NO_INITIAL_IMAGE, :X, type: Android.android_ui_shortcut)
      end
    end
  end
end
