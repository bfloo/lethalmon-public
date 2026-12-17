# Menu des touches lisible au tactile (#15). Sur Android, les 4 colonnes clavier affichaient
# toutes "A" (Sf::Keyboard.localize ne nomme aucune touche sans clavier physique, comme #12).
# La 1re colonne montre à la place l'image du bouton tactile qui déclenche la touche (celle
# affichée à l'écran), les 3 autres colonnes clavier sont masquées et ←/→ passent directement
# de la colonne tactile à la colonne manette (manette Bluetooth, inchangée).
# Les 5 cases d'une ligne restent dans @buttons (index ligne * 5 + colonne) : la case tactile
# remplace la 1re, des sprites vides remplacent les 3 suivantes.
if PSDK_PLATFORM == :android && defined?(LiteRGSS::TouchOverlay)
  module UI
    # Show the touch button triggering a key in the key binding menu
    class TouchKeyBinding < Sprite
      # @return [Symbol] the key the button describe
      attr_reader :key

      # @param viewport [Viewport]
      # @param key [Symbol] Input key
      def initialize(viewport, key)
        super(viewport)
        @key = key
        update
      end

      # Index of the Input::Keys slot replaced by a touch binding without touch button (L2, HOME...)
      # @return [Integer]
      def index
        return 0
      end

      # Update the image of the touch button
      def update
        button = AndroidTouch.button_for(Input::Keys[@key].compact)
        return if button == @button

        @button = button
        self.bitmap = button && AndroidTouch.image(button)
      end
    end

    class KeyBindingViewer
      module TouchColumn
        # Only the touch column (0) and the controller column (4) can be selected
        def key_index=(value)
          value = (@key_index.to_i >= 4 ? 0 : 4) if value.between?(1, 3)
          super(value)
        end

        private

        def create_key(index, name, *args)
          super
          row = @buttons.size - 5
          @buttons[row].visible = false
          @buttons[row] = push(LT_X, FKT_Y + 16 * index, nil, name, type: TouchKeyBinding)
          1.upto(3) do |column|
            @buttons[row + column].visible = false
            @buttons[row + column] = add_sprite(LT_X + column * 16, FKT_Y + 16 * index, nil)
          end
        end
      end
      prepend TouchColumn
    end
  end
end
