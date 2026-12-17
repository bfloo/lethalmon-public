module GamePlay
  # Atelier de canne à pêche : choisir un emplacement, puis acheter ou équiper un niveau
  class FishingUpgrades < BaseCleanUpdate::FrameBalanced
    AIU_KEY2METHOD = { A: :action_a, B: :action_b }
    # Actions des boutons de contrôle à la souris (A, X, Y, B)
    MOUSE_BUTTON_ACTIONS = [:action_a, nil, nil, :action_b]

    def update_graphics
      @composition.update
    end

    # @return [Boolean]
    def update_inputs
      return false unless automatic_input_update(AIU_KEY2METHOD)

      return @composition.panel_open? ? update_row_navigation : update_slot_navigation
    end

    # @param moved [Boolean]
    # @return [Boolean]
    def update_mouse(moved)
      update_mouse_ctrl_buttons(@base_ui.ctrl, MOUSE_BUTTON_ACTIONS)
      return false unless moved || Mouse.trigger?(:LEFT)

      @composition.panel_open? ? update_row_mouse(moved) : update_slot_mouse
      return false
    end

    def dispose
      super
      @composition&.dispose_leaders
    end

    private

    def create_graphics
      create_viewport
      @base_ui = UI::FishingUpgrades::BaseUI.new(@viewport, button_texts)
      @composition = UI::FishingUpgrades::Composition.new(@viewport)
      Graphics.sort_z
    end

    # @return [Array<String, nil>] A = Choisir, B = Quitter (Retour dans la liste)
    def button_texts
      return [text(5), nil, nil, text(@composition&.panel_open? ? 6 : 7)]
    end

    # @param id [Integer]
    # @return [String]
    def text(id)
      return UI::FishingUpgrades.text(id)
    end

    # @return [Boolean]
    def update_slot_navigation
      if Input.repeat?(:LEFT) || Input.repeat?(:UP)
        change_slot(-1)
      elsif Input.repeat?(:RIGHT) || Input.repeat?(:DOWN)
        change_slot(1)
      else
        return true
      end
      return false
    end

    # @param delta [Integer]
    def change_slot(delta)
      play_cursor_se
      @composition.select_slot(@composition.slot_index + delta)
    end

    # @return [Boolean]
    def update_row_navigation
      if Input.repeat?(:UP)
        play_cursor_se if @composition.select_row(@composition.row_index - 1)
      elsif Input.repeat?(:DOWN)
        play_cursor_se if @composition.select_row(@composition.row_index + 1)
      else
        return true
      end
      return false
    end

    def update_slot_mouse
      return unless Mouse.trigger?(:LEFT) && (slot = @composition.slot_under_mouse)

      @composition.select_slot(slot)
      action_a
    end

    # @param moved [Boolean]
    def update_row_mouse(moved)
      return unless (row = @composition.row_under_mouse)

      play_cursor_se if @composition.select_row(row) && moved
      use_selected_level if Mouse.trigger?(:LEFT)
    end

    # Ouvre la liste, ou agit sur le niveau sélectionné
    def action_a
      return use_selected_level if @composition.panel_open?

      play_decision_se
      @composition.open_panel
      @base_ui.button_texts = button_texts
    end

    # Ferme la liste, ou quitte l'atelier
    def action_b
      play_cancel_se
      return @running = false unless @composition.panel_open?

      @composition.close_panel
      @base_ui.button_texts = button_texts
    end

    def use_selected_level
      slot = @composition.current_slot
      level = @composition.current_level
      case Fishing::Upgrades.status(slot, level)
      when :owned
        play_decision_se
        Fishing::Upgrades.equip(slot, level)
        @composition.refresh
      when :buyable
        buy_level(slot, level)
      when :locked
        play_buzzer_se
        next_level = Fishing::Upgrades.owned_level(slot) + 1
        display_message_and_wait(format(text(14), name: UI::FishingUpgrades.level_name(slot, next_level)))
      else
        play_buzzer_se
      end
    end

    # @param slot [Symbol]
    # @param level [Integer]
    def buy_level(slot, level)
      name = UI::FishingUpgrades.level_name(slot, level)
      price = Fishing::Upgrades.level_data(slot, level)[:price]
      if PFM.game_state.money < price
        play_buzzer_se
        return display_message_and_wait(text(13))
      end

      question = format(text(12), name: name, price: UI::FishingUpgrades.format_amount(price))
      choice = display_message_and_wait(question, 1, text_get(11, 27), text_get(11, 28))
      return unless choice == 0 && Fishing::Upgrades.buy(slot, level)

      $game_system.se_play(Configs.sounds.buy_se)
      @composition.refresh
      display_message_and_wait(format(text(15), name: name))
    end
  end

  class << self
    # Ouvre l'atelier de canne à pêche
    def open_fishing_upgrades
      current_scene.call_scene(FishingUpgrades)
    end
  end
end

class Interpreter
  # Ouvre l'atelier de canne à pêche (Call Script du PNJ vendeur)
  def open_fishing_upgrades
    GamePlay.open_fishing_upgrades
  end
end
