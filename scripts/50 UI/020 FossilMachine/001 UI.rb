module UI
  # Machine à fossiles de Jérémy : deux emplacements de fossile à gauche, le Pokémon obtenu dans la chambre à droite.
  # Positions et tailles dans 000 Layout.rb ; images dans graphics/interface/fossil_machine/.
  module FossilMachine
    # Dossier des images
    FOLDER = 'fossil_machine/'
    # Fichier de textes de l'écran (Data/Text/Dialogs/150002.csv), séparé des dialogues d'event : PSDK régénère
    # ceux-ci depuis les events et effacerait les lignes ajoutées à la main
    TEXT_FILE = 150_002
    # Largeur du nom sous un emplacement
    SLOT_LABEL_WIDTH = 104
    # Côté d'une icône d'objet
    ICON_SIZE = 32
    # Largeur du nom et du prix sous la chambre
    RESULT_TEXT_WIDTH = 160
    # Frames entre deux clignotements de l'élément sélectionné
    BLINK_DELAY = 20
    # Couleurs de texte (graphics/windowskins/_colors.png)
    LIGHT_COLOR = 9
    HINT_COLOR = 17
    MONEY_COLOR = 16

    module_function

    # @param id [Integer] ligne de 150002.csv
    # @return [String]
    def text(id)
      return ext_text(TEXT_FILE, id)
    end

    # @param amount [Integer]
    # @return [String] « 12 500 »
    def format_amount(amount)
      return amount.to_s.reverse.scan(/\d{1,3}/).join(' ').reverse
    end

    # Fond fixe et barre de boutons
    class BaseUI < GenericBase
      private

      def background_filename
        return "#{FOLDER}background"
      end

      def button_background_filename
      end

      def create_background_animation
      end
    end

    # Emplacement de fossile : cadre (normal, sélectionné, désactivé), icône et nom dessous
    class SlotFrame < SpriteStack
      # @param viewport [Viewport]
      # @param x [Integer]
      # @param y [Integer]
      def initialize(viewport, x, y)
        super(viewport, x, y)
        @frame = add_sprite(0, 0, "#{FOLDER}slot", 3, 1, type: SpriteSheet)
        offset = (SLOT_SIZE - ICON_SIZE) / 2
        @icon = add_sprite(offset, offset, NO_INITIAL_IMAGE, type: ItemSprite)
        @empty = add_sprite(offset, offset, "#{FOLDER}empty")
        @label = add_text((SLOT_SIZE - SLOT_LABEL_WIDTH) / 2, SLOT_SIZE + 2, SLOT_LABEL_WIDTH, 16, nil.to_s, 1, color: LIGHT_COLOR)
        @enabled = true
        @focused = false
      end

      # @param item [Symbol, nil] fossile placé
      # @param enabled [Boolean] si l'emplacement sert (le second ne sert qu'aux fossiles Gen 8)
      def show(item, enabled)
        @enabled = enabled
        @icon.data = item if item
        @icon.visible = enabled && !item.nil?
        @empty.visible = enabled && item.nil?
        @label.visible = enabled
        @label.text = item ? data_item(item).name : FossilMachine.text(14)
        @label.load_color(item ? LIGHT_COLOR : HINT_COLOR)
        refresh_frame
      end

      # @param value [Boolean]
      def focused=(value)
        return if @focused == value

        @focused = value
        refresh_frame
      end

      private

      def refresh_frame
        @frame.sx = @enabled ? (@focused ? 1 : 0) : 2
      end
    end

    # Chambre de la machine : aperçu du Pokémon obtenu (nom, niveau, prix de vente), ou une consigne
    class ResultChamber < SpriteStack
      # @param viewport [Viewport]
      def initialize(viewport)
        super(viewport, *RESULT_POS)
        @frame = add_sprite(0, 0, "#{FOLDER}result", 2, 1, type: SpriteSheet)
        @face = add_sprite(RESULT_SIZE / 2, RESULT_SIZE / 2, NO_INITIAL_IMAGE, false, type: PokemonFaceSprite)
        @level = add_text(14, 6, RESULT_SIZE - 28, 16, nil.to_s, 1, color: HINT_COLOR)
        @hint = add_text(12, 0, RESULT_SIZE - 24, 16, nil.to_s, 1, color: HINT_COLOR)
        @hint_y = @hint.y
        text_x = (RESULT_SIZE - RESULT_TEXT_WIDTH) / 2
        @name = add_text(text_x, RESULT_SIZE + 3, RESULT_TEXT_WIDTH, 16, nil.to_s, 1, color: LIGHT_COLOR)
        @price = add_text(text_x, RESULT_SIZE + 19, RESULT_TEXT_WIDTH, 16, nil.to_s, 1, color: MONEY_COLOR)
      end

      # Affiche le Pokémon que donnerait la machine
      # @param species [Symbol]
      def show_pokemon(species)
        pokemon = FossilRevival.create(species, preview: true)
        @face.data = pokemon
        @face.set_origin(@face.width / 2, @face.height / 2)
        @level.text = format(FossilMachine.text(7), level: pokemon.level)
        @name.text = pokemon.name
        price = FossilMachine.format_amount(PriceCreatures.calculate_creature_price(pokemon))
        @price.text = format(FossilMachine.text(8), price: price)
        details_visible(true)
      end

      # Affiche une consigne à la place du Pokémon, centrée dans la chambre
      # @param text [String]
      def show_hint(text)
        @face.data = nil
        details_visible(false)
        @hint.multiline_text = text
        lines = @hint.text.count("\n") + 1
        @hint.y = @hint_y + (RESULT_SIZE - lines * 16) / 2
      end

      # @param value [Boolean]
      def focused=(value)
        @frame.sx = value ? 1 : 0
      end

      # Anime le sprite du Pokémon (GIF)
      def update
        @face.update if @face.visible
      end

      private

      # @param visible [Boolean] si l'on montre le Pokémon (sinon la consigne)
      def details_visible(visible)
        @level.visible = @name.visible = @price.visible = visible
        @hint.visible = !visible
      end
    end

    # Liste des fossiles du sac, en grille d'icônes
    class FossilPicker < SpriteStack
      # @return [Integer] case sélectionnée
      attr_reader :index

      # @param viewport [Viewport]
      def initialize(viewport)
        super(viewport, *PICKER_POS)
        add_sprite(0, 0, "#{FOLDER}picker")
        add_text(6, 1, PICKER_SIZE[0] - 12, 16, FossilMachine.text(9), 1, color: LIGHT_COLOR)
        @icons = Array.new(GRID_COLUMNS * GRID_ROWS) do |index|
          x, y = cell_position(index)
          add_sprite(x + 1, y + 1, NO_INITIAL_IMAGE, type: ItemSprite)
        end
        @cursor = add_sprite(0, 0, "#{FOLDER}cursor")
        @name = add_text(6, PICKER_SIZE[1] - 20, PICKER_SIZE[0] - 12, 16, nil.to_s, 1, color: LIGHT_COLOR)
        @items = []
        @index = 0
        self.visible = false
      end

      # @param items [Array<Symbol>] fossiles proposés (au plus GRID_COLUMNS * GRID_ROWS)
      # @param index [Integer] case sélectionnée à l'ouverture
      def open(items, index)
        @items = items.first(@icons.size)
        self.visible = true # ré-affiche tout : les cases vides sont recachées juste après
        @icons.each_with_index do |icon, icon_index|
          next icon.visible = false unless (item = @items[icon_index])

          icon.data = item
        end
        show_index(index)
      end

      # @return [Symbol]
      def current_item
        return @items[@index]
      end

      # @param value [Integer]
      # @return [Boolean] si la sélection a changé (rien hors de la liste)
      def select_index(value)
        return false if value == @index || !(0...@items.size).cover?(value)

        show_index(value)
        return true
      end

      # @return [Integer, nil] case sous la souris
      def index_under_mouse
        return nil unless visible

        mx, my = translate_mouse_coords
        mx = mx.to_i - GRID_ORIGIN[0]
        my = my.to_i - GRID_ORIGIN[1]
        return nil if mx < 0 || my < 0 || mx % CELL_PITCH >= CELL_SIZE || my % CELL_PITCH >= CELL_SIZE

        column = mx / CELL_PITCH
        index = (my / CELL_PITCH) * GRID_COLUMNS + column
        return column < GRID_COLUMNS && index < @items.size ? index : nil
      end

      private

      # @param value [Integer]
      def show_index(value)
        @index = value
        x, y = cell_position(value)
        @cursor.set_position(@x + x - 1, @y + y - 1)
        item = current_item
        @name.text = "#{data_item(item).name} x#{PFM.game_state.bag.item_quantity(item)}"
      end

      # @param index [Integer]
      # @return [Array<Integer>] position de la case dans la liste
      def cell_position(index)
        return GRID_ORIGIN[0] + (index % GRID_COLUMNS) * CELL_PITCH, GRID_ORIGIN[1] + (index / GRID_COLUMNS) * CELL_PITCH
      end
    end

    # Écran complet : titre, emplacements, flèche, chambre et liste des fossiles
    class Composition < SpriteStack
      # Valeur de focus de la chambre (0 et 1 sont les emplacements)
      RESULT = 2
      # @return [Integer] élément sélectionné
      attr_reader :focus
      # @return [Array<Symbol, nil>] fossiles placés
      attr_reader :items

      # @param viewport [Viewport]
      def initialize(viewport)
        super(viewport)
        @items = [nil, nil]
        @focus = 0
        @last_slot = 0
        add_text(8, 3, 200, 16, FossilMachine.text(0), color: LIGHT_COLOR)
        @slots = SLOT_POSITIONS.map { |x, y| SlotFrame.new(viewport, x, y) }
        @arrow = add_sprite(*ARROW_POS, "#{FOLDER}arrow", 1, 2, type: SpriteSheet)
        @chamber = ResultChamber.new(viewport)
        @picker = FossilPicker.new(viewport)
        @picker.z = 10
        refresh
        self.focus = 0
      end

      def update
        @chamber.update
        light_focus((Graphics.frame_count / BLINK_DELAY).even?) unless picker_open?
      end

      # @return [Symbol, nil] Pokémon obtenu avec les fossiles placés
      def result_species
        return FossilRevival.result(*@items)
      end

      # @return [Boolean] si le premier fossile est une moitié Gen 8 (le second emplacement sert alors)
      def pair?
        return FossilRevival.half?(@items[0])
      end

      # @param index [Integer]
      # @return [Boolean]
      def slot_enabled?(index)
        return index == 0 || pair?
      end

      # @return [Boolean] si la chambre est sélectionnée
      def result_focused?
        return @focus == RESULT
      end

      # @param value [Integer]
      def focus=(value)
        @focus = value
        @last_slot = value unless value == RESULT
        light_focus(true)
      end

      # @param direction [Symbol] :UP, :DOWN, :LEFT ou :RIGHT
      # @return [Integer, nil] élément atteint dans cette direction, nil s'il n'y en a pas
      def focus_target(direction)
        case direction
        when :UP then return 0 if @focus == 1
        when :DOWN then return 1 if @focus == 0 && slot_enabled?(1)
        when :RIGHT then return RESULT if !result_focused? && result_species
        when :LEFT then return @last_slot if result_focused?
        end
        return nil
      end

      # @return [Array<Symbol>] fossiles du sac proposés pour l'emplacement sélectionné
      def candidates
        return FossilRevival.owned if @focus == 0

        return FossilRevival.owned(FossilRevival.partners(@items[0]))
      end

      # @return [Boolean]
      def picker_open?
        return @picker.visible
      end

      # Ouvre la liste pour l'emplacement sélectionné, qui reste allumé pendant le choix
      # @param candidates [Array<Symbol>]
      def open_picker(candidates)
        light_focus(true)
        @picker.open(candidates, candidates.index(@items[@focus]) || 0)
      end

      def close_picker
        @picker.visible = false
      end

      # @param delta [Integer]
      # @return [Boolean] si le curseur a bougé
      def move_picker(delta)
        return @picker.select_index(@picker.index + delta)
      end

      # @return [Integer, nil]
      def picker_index_under_mouse
        return @picker.index_under_mouse
      end

      # @param index [Integer]
      # @return [Boolean] si la sélection a changé
      def select_picker_index(index)
        return @picker.select_index(index)
      end

      # Place le fossile choisi dans l'emplacement sélectionné, puis sélectionne l'étape suivante
      def place_picked_fossil
        @items[@focus] = @picker.current_item
        @items[1] = nil if @focus == 0 && !FossilRevival.partners(@items[0]).include?(@items[1])
        close_picker
        refresh
        self.focus = next_focus
      end

      # @return [Integer, nil] élément utilisable sous la souris
      def target_under_mouse
        return RESULT if result_species && @chamber.simple_mouse_in?

        return @slots.each_index.find { |index| slot_enabled?(index) && @slots[index].simple_mouse_in? }
      end

      private

      # @return [Integer] étape qui suit le remplissage de l'emplacement sélectionné
      def next_focus
        return RESULT if result_species
        return 1 if slot_enabled?(1) && @items[1].nil?

        return @focus
      end

      # Allume l'élément sélectionné (ou l'éteint, pour le clignotement)
      # @param lit [Boolean]
      def light_focus(lit)
        @slots.each_with_index { |slot, index| slot.focused = lit && index == @focus }
        @chamber.focused = lit && result_focused?
      end

      def refresh
        @slots.each_with_index { |slot, index| slot.show(@items[index], slot_enabled?(index)) }
        species = result_species
        @arrow.sy = species ? 1 : 0
        return @chamber.show_pokemon(species) if species

        @chamber.show_hint(FossilMachine.text(pair? ? 6 : 5))
      end
    end
  end
end
