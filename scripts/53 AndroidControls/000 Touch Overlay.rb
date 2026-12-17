# Contrôles tactiles Android : ceux de LiteRGSS (LiteRGSS::TouchOverlay, dessinés par le moteur
# par-dessus le jeu), pokemonsdk n'ayant plus Input::InputTouch. Chaque bouton envoie sa touche
# clavier fixe (Entrée pour a, Échap pour b...), que Input::Keys associe à une touche PSDK : le
# menu des touches réassigne un bouton en déplaçant sa touche clavier dans Input::Keys.
if PSDK_PLATFORM == :android && defined?(LiteRGSS::TouchOverlay)
  module AndroidTouch
    Overlay = LiteRGSS::TouchOverlay

    module_function

    # @return [Array<Integer>] touches clavier propres aux boutons tactiles
    def scancodes
      return Overlay::BUTTON_KEYS.keys.map { |name| Overlay.own_scancode(name) }
    end

    # @param codes [Array<Integer>] touches clavier associées à une touche PSDK
    # @param names [Array<String>] boutons à examiner, dans l'ordre
    # @return [String, nil] premier de ces boutons tactiles qui envoie l'une de ces touches
    def button_for(codes, names = Overlay::BUTTON_KEYS.keys)
      return names.find { |name| codes.include?(Overlay.button_scancode(name)) }
    end

    # @param name [String] bouton tactile ('a', 'up'...)
    # @return [Texture] son image, telle qu'affichée à l'écran
    def image(name)
      @images ||= {}
      texture = @images[name]
      # Le soft reset détruit toutes les textures
      @images[name] = texture = Texture.new(Overlay.image(name), true) if !texture || texture.disposed?
      return texture
    end
  end
end
