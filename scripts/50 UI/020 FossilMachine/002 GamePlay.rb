module GamePlay
  # Machine à fossiles de Jérémy : placer un fossile (ou deux moitiés Gen 8), voir le Pokémon obtenu, valider.
  # La résurrection elle-même est faite par l'event après sa mise en scène (Interpreter#revive_fossil).
  class FossilMachine < BaseCleanUpdate::FrameBalanced
    AIU_KEY2METHOD = { A: :action_a, B: :action_b }
    # Actions des boutons de contrôle à la souris (A, X, Y, B)
    MOUSE_BUTTON_ACTIONS = [:action_a, nil, nil, :action_b]
    # Touches de déplacement entre les emplacements et la chambre
    FOCUS_KEYS = %i[UP DOWN LEFT RIGHT].freeze
    # Déplacement du curseur dans la liste des fossiles selon la touche
    PICKER_MOVES = {
      LEFT: -1, RIGHT: 1, UP: -UI::FossilMachine::GRID_COLUMNS, DOWN: UI::FossilMachine::GRID_COLUMNS
    }.freeze

    # Fossiles validés par le joueur, nil s'il a quitté sans valider
    # @return [Array<Symbol>, nil]
    attr_reader :selection

    def update_graphics
      @composition.update
    end

    # @return [Boolean]
    def update_inputs
      return false unless automatic_input_update(AIU_KEY2METHOD)

      return @composition.picker_open? ? update_picker_navigation : update_focus_navigation
    end

    # @param moved [Boolean]
    # @return [Boolean]
    def update_mouse(moved)
      update_mouse_ctrl_buttons(@base_ui.ctrl, MOUSE_BUTTON_ACTIONS)
      return false unless moved || Mouse.trigger?(:LEFT)

      @composition.picker_open? ? update_picker_mouse(moved) : update_focus_mouse
      return false
    end

    private

    def create_graphics
      create_viewport
      @base_ui = UI::FossilMachine::BaseUI.new(@viewport, button_texts)
      @composition = UI::FossilMachine::Composition.new(@viewport)
      Graphics.sort_z
    end

    # @return [Array<String, nil>] A = Choisir (Ressusciter sur la chambre), B = Quitter (Retour dans la liste)
    def button_texts
      return [text(1), nil, nil, text(3)] if @composition&.picker_open?

      return [text(@composition&.result_focused? ? 2 : 1), nil, nil, text(4)]
    end

    # @param id [Integer]
    # @return [String]
    def text(id)
      return UI::FossilMachine.text(id)
    end

    # @return [Boolean]
    def update_focus_navigation
      return true unless (direction = FOCUS_KEYS.find { |key| Input.repeat?(key) })

      if (target = @composition.focus_target(direction))
        play_cursor_se
        change_focus(target)
      end
      return false
    end

    # @param target [Integer]
    def change_focus(target)
      @composition.focus = target
      @base_ui.button_texts = button_texts
    end

    # @return [Boolean]
    def update_picker_navigation
      key, delta = PICKER_MOVES.find { |move_key, _| Input.repeat?(move_key) }
      return true unless key

      play_cursor_se if @composition.move_picker(delta)
      return false
    end

    def update_focus_mouse
      return unless Mouse.trigger?(:LEFT) && (target = @composition.target_under_mouse)

      change_focus(target)
      action_a
    end

    # @param moved [Boolean]
    def update_picker_mouse(moved)
      return unless (index = @composition.picker_index_under_mouse)

      play_cursor_se if @composition.select_picker_index(index) && moved
      choose_fossil if Mouse.trigger?(:LEFT)
    end

    # Ouvre la liste de l'emplacement, choisit le fossile, ou lance la résurrection depuis la chambre
    def action_a
      return choose_fossil if @composition.picker_open?
      return confirm_revival if @composition.result_focused?

      open_picker
    end

    # Ferme la liste, ou quitte la machine sans rien ressusciter
    def action_b
      play_cancel_se
      return @running = false unless @composition.picker_open?

      @composition.close_picker
      @base_ui.button_texts = button_texts
    end

    def open_picker
      candidates = @composition.candidates
      if candidates.empty?
        play_buzzer_se
        return display_message_and_wait(text(@composition.focus == 0 ? 11 : 10))
      end

      play_decision_se
      @composition.open_picker(candidates)
      @base_ui.button_texts = button_texts
    end

    def choose_fossil
      play_decision_se
      @composition.place_picked_fossil
      @base_ui.button_texts = button_texts
    end

    def confirm_revival
      return play_buzzer_se unless (species = @composition.result_species)

      play_decision_se
      question = format(text(@composition.pair? ? 13 : 12), name: data_creature(FossilRevival.revival(species).first).name)
      return unless display_message_and_wait(question, 1, text_get(11, 27), text_get(11, 28)) == 0

      @selection = @composition.items.compact
      @running = false
    end
  end

  class << self
    # Ouvre la machine à fossiles de Jérémy
    # @yieldparam scene [FossilMachine]
    def open_fossil_machine(&block)
      current_scene.call_scene(FossilMachine, &block)
    end
  end
end
