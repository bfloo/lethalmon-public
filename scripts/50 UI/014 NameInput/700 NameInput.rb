module Input
  # Scancodes des touches enfoncées lors de la dernière lecture des événements de la fenêtre :
  # Input::Keys ne garde que la touche PSDK (:A, :B...), pas la touche clavier qui l'a déclenchée
  module FrameScancodes
    # @return [Array<Integer>]
    def frame_scancodes
      @frame_scancodes ||= []
    end

    def swap_states
      super
      frame_scancodes.clear
    end

    private

    def on_key_down(code, key, alt = false)
      frame_scancodes << key
      super
    end
  end
  singleton_class.prepend(FrameScancodes)
end

module GamePlay
  # Name input scene
  class NameInput < GamePlay::BaseCleanUpdate::FrameBalanced
    # Touches Entrée du clavier
    ENTER_SCANCODES = [Sf::Keyboard::Scancode::Enter, Sf::Keyboard::Scancode::NumpadEnter].freeze
    # Attente du texte "\n" qui suit une Entrée (s) : le ✓ du clavier Android (ImeBridge du
    # runtime) envoie Entrée enfoncée, puis 100 ms plus tard Entrée relâchée + le texte "\n"
    ENTER_TEXT_TIMEOUT = 0.4

    def joypad_update_inputs
      return true if Input::Keyboard.press?(Input::Keyboard::LShift) || Input::Keyboard.press?(Input::Keyboard::RShift)
      return wait_enter_text if @enter_cancel_deadline

      # Bouton A/Croix → confirmer
      if Input.trigger?(:A)
        confirm_name
        return false
      end
      # Bouton B/Rond → annuler (retour au nom par défaut)
      if Input.trigger?(:B)
        # Entrée liée à B (boutons tactiles a/b échangés dans le menu des touches) : le ✓ du clavier
        # Android annulait la saisie. Son "\n" la valide (update_inputs) ; sans "\n", c'était le
        # bouton tactile ou une vraie touche Entrée : on annule.
        return wait_enter_text if (Input.frame_scancodes & ENTER_SCANCODES).any?

        cancel_name
        return false
      end
      return true
    end

    private

    def cancel_name
      @return_name = @default_name
      @running = false
    end

    # Laisse le "\n" du clavier arriver ; annule passé le délai
    # @return [Boolean] false : aucune autre entrée pendant l'attente
    def wait_enter_text
      now = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      @enter_cancel_deadline ||= now + ENTER_TEXT_TIMEOUT
      cancel_name if now >= @enter_cancel_deadline
      return false
    end
  end
end
