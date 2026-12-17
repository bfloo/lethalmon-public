# Option « Visuel touches » (keyboard_binding) retirée des Options sur Android : sans effet, le
# visuel Xbox y est imposé (Android.android_ui_shortcut). La taille des boutons tactiles se règle
# dans l'écran Contrôles de l'appli (menu outils de la manette).
if PSDK_PLATFORM == :android && defined?(LiteRGSS::TouchOverlay)
  module GamePlay
    class Options < BaseCleanUpdate::FrameBalanced
      module HideKeyVisualsOption
        def load_options
          @order = @order.dup # protège Configs.game_options.order
          @order.delete(:keyboard_binding)
          super
        end
      end
      prepend HideKeyVisualsOption
    end
  end
end
