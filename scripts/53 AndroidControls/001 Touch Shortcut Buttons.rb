# Boutons tactiles Reset et Touches (#15) : sur Android, F12 (soft reset) et F1 (menu des
# touches) n'existent pas sans clavier. Deux boutons dans les coins du haut de l'écran, loin
# des pouces, font la même chose :
# - Reset (haut gauche) : appui long RESET_HOLD_TIME ;
# - Touches (haut droite) : un appui ouvre GamePlay::KeyBinding, comme F1.
# Ce sont des boutons de LiteRGSS::TouchOverlay (000 Touch Overlay.rb) : ils n'envoient aucune
# touche, les procs Scheduler ci-dessous lisent leur état. LiteRGSS les recrée après un soft reset.
if PSDK_PLATFORM == :android && defined?(LiteRGSS::TouchOverlay)
  module AndroidTouch
    # Durée d'appui sur Reset avant de relancer le jeu, en secondes
    RESET_HOLD_TIME = 1.0
    RESET_BUTTON = 'reset'
    KEY_BINDING_BUTTON = 'key_binding'

    module_function

    # Tell if the long press on Reset is over
    # @note Armed only once released: right after a reset the finger may still be on the button
    # @return [Boolean]
    def reset_requested?
      held = Overlay.held_for(RESET_BUTTON)
      @reset_armed = true unless held
      return false unless held && @reset_armed && held >= RESET_HOLD_TIME

      @reset_armed = false
      return true
    end

    # Tell if the Touches button was pressed at this frame
    # @return [Boolean]
    def key_binding_requested?
      return Overlay.triggered?(KEY_BINDING_BUTTON)
    end
  end

  # Après le chargement des caches d'images (Graphics.on_start de 901 RPG__Cache.rb). Les images
  # sont relues à chaque reconstruction des boutons : le soft reset détruit les textures, et la
  # manette les relit d'elle-même (LiteRGSS 1.12.0+, PSDK-android 1.8.0+).
  Graphics.on_start do
    AndroidTouch::Overlay.add_button(AndroidTouch::RESET_BUTTON, -> { RPG::Cache.interface('touch/reset') },
                                     anchor: :top_left)
    AndroidTouch::Overlay.add_button(AndroidTouch::KEY_BINDING_BUTTON, -> { RPG::Cache.interface('touch/input') },
                                     anchor: :top_right)
  end

  unless PARGV[:worldmap] || PARGV[:test] || PARGV[:tags]
    # Même séquence que le proc 'SoftReset' de PSDK (F12)
    Scheduler.add_proc(:on_update, :any, 'Android touch soft reset', 10**99) do
      next unless AndroidTouch.reset_requested?
      next if $scene.is_a?(Yuki::SoftReset)

      $scene&.instance_variable_set(:@running, false)
      $scene = Yuki::SoftReset.new
      puts 'Soft resetting (touch)...'
      raise Reset, ''
    end

    # Même ouverture que le proc 'KeyBinding addition' de PSDK (F1). Dans le menu lui-même, le
    # bouton est lu par GamePlay::KeyBinding (002 Key Binding Touch.rb)
    Scheduler.add_proc(:on_update, :any, 'Android touch key binding', 0) do
      next if $scene.is_a?(GamePlay::KeyBinding)
      next unless AndroidTouch.key_binding_requested?
      # Pas même un message posé mais pas encore affiché : KeyBinding le volerait (0 Temporaire 177)
      next if KeyBindingShortcutGuard.message_pending?

      Studio::Text.load unless $options
      GamePlay::KeyBinding.new.main
      Graphics.transition
    end
  end
end
