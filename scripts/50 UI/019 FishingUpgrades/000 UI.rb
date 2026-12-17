module UI
  # Atelier de canne à pêche : la canne au centre, un carré par amélioration relié à sa pièce.
  # Images dans graphics/interface/fishing/upgrades/ (formats détaillés dans scripts/52 Fishing/README.md)
  module FishingUpgrades
    # Dossier des images
    FOLDER = 'fishing/upgrades/'
    # Position de rod.png
    ROD_POS = [60, 56]
    # Côté d'un carré d'emplacement
    SLOT_SIZE = 30
    # Côté d'une icône
    ICON_SIZE = 24
    # Largeur du libellé sous un carré
    SLOT_LABEL_WIDTH = 72
    # Panneau des niveaux
    PANEL_SIZE = [146, 188]
    PANEL_Y = 22
    PANEL_MARGIN = 6
    # Lignes du panneau
    ROW_Y = 22
    ROW_HEIGHT = 36
    SELECTOR_SIZE = [138, 34]
    DESCRIPTION_Y = 136
    # Frames entre deux clignotements du carré sélectionné
    BLINK_DELAY = 20
    # Couleur du statut d'un niveau
    STATUS_COLORS = { equipped: 13, owned: 9, buyable: 16, locked: 7 }
    # Couleur des textes clairs
    LIGHT_COLOR = 9
    # Couleur de l'argent
    MONEY_COLOR = 16
    # Couleur des traits reliant les carrés à la canne
    LEADER_COLOR = [250, 215, 90]

    module_function

    # @param id [Integer] ligne de 51.csv
    # @return [String]
    def text(id)
      return ext_text(Fishing::TEXT_FILE, id)
    end

    # @param amount [Integer]
    # @return [String] « 12 500 »
    def format_amount(amount)
      return amount.to_s.reverse.scan(/\d{1,3}/).join(' ').reverse
    end

    # @param amount [Integer]
    # @return [String] « 12 500 $ »
    def money_text(amount)
      return format(text(11), money: format_amount(amount))
    end

    # @param slot [Symbol]
    # @param level [Integer]
    # @return [String]
    def level_name(slot, level)
      return text(Fishing::Upgrades.level_data(slot, level)[:name])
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

    # Carré d'emplacement : cadre, icône du niveau équipé, libellé
    class SlotButton < SpriteStack
      # @param viewport [Viewport]
      # @param slot [Symbol]
      # @param textures [Hash{Symbol => Texture}] :slot, :empty et :icons
      def initialize(viewport, slot, textures)
        config = Fishing::Upgrades.config(slot)
        super(viewport, *config[:slot])
        @slot = slot
        @textures = textures
        @frame = add_sprite(0, 0, NO_INITIAL_IMAGE)
        @frame.bitmap = textures[:slot]
        @icon = add_sprite((SLOT_SIZE - ICON_SIZE) / 2, (SLOT_SIZE - ICON_SIZE) / 2, NO_INITIAL_IMAGE)
        label_x = (@x - (SLOT_LABEL_WIDTH - SLOT_SIZE) / 2).clamp(2, viewport.rect.width - SLOT_LABEL_WIDTH - 2) - @x
        add_text(label_x, SLOT_SIZE + 2, SLOT_LABEL_WIDTH, 16, FishingUpgrades.text(config[:name]), 1, color: LIGHT_COLOR)
        self.highlighted = false
        refresh
      end

      def refresh
        level = Fishing::Upgrades.equipped_level(@slot)
        if level > 0
          @icon.bitmap = @textures[:icons]
          @icon.src_rect.set((level - 1) * ICON_SIZE, 0, ICON_SIZE, ICON_SIZE)
        else
          @icon.bitmap = @textures[:empty]
        end
      end

      # @param value [Boolean]
      def highlighted=(value)
        @frame.src_rect.set(value ? SLOT_SIZE : 0, 0, SLOT_SIZE, SLOT_SIZE)
      end
    end

    # Liste des niveaux d'un emplacement
    class LevelPanel < SpriteStack
      # @param viewport [Viewport]
      # @param textures [Hash{Symbol => Texture}] :panel, :selector
      # @param row_count [Integer] nombre maximal de niveaux
      def initialize(viewport, textures, row_count)
        super(viewport)
        add_sprite(0, 0, NO_INITIAL_IMAGE).bitmap = textures[:panel]
        @title = add_text(6, 4, PANEL_SIZE[0] - 12, 16, nil.to_s, 1, color: LIGHT_COLOR)
        @selector = add_sprite((PANEL_SIZE[0] - SELECTOR_SIZE[0]) / 2, ROW_Y, NO_INITIAL_IMAGE)
        @selector.bitmap = textures[:selector]
        @rows = Array.new(row_count) { |index| create_row(index) }
        @description = add_text(8, DESCRIPTION_Y, PANEL_SIZE[0] - 16, 16, nil.to_s, color: LIGHT_COLOR)
        self.visible = false
      end

      # @param slot [Symbol]
      # @param x [Integer]
      # @param icons [Texture]
      # @param row_index [Integer]
      def open(slot, x, icons, row_index)
        @slot = slot
        @icons = icons
        set_position(x, PANEL_Y)
        self.visible = true
        refresh(row_index)
      end

      # Redessine les lignes (après un visible = true, qui ré-affiche tout)
      # @param row_index [Integer]
      def refresh(row_index)
        levels = Fishing::Upgrades.levels(@slot)
        @title.text = FishingUpgrades.text(Fishing::Upgrades.config(@slot)[:name])
        @rows.each_with_index do |row, index|
          row.each_value { |element| element.visible = index < levels.size }
          refresh_row(row, index + 1) if index < levels.size
        end
        @selector.y = @y + ROW_Y + row_index * ROW_HEIGHT
        @description.multiline_text = FishingUpgrades.text(levels[row_index][:description])
      end

      # @return [Integer, nil] ligne sous la souris
      def row_under_mouse
        return nil unless visible

        return @rows.index { |row| row[:hitbox].visible && row[:hitbox].simple_mouse_in? }
      end

      private

      # @param index [Integer]
      # @return [Hash]
      def create_row(index)
        y = ROW_Y + index * ROW_HEIGHT
        hitbox = add_sprite((PANEL_SIZE[0] - SELECTOR_SIZE[0]) / 2, y, NO_INITIAL_IMAGE)
        hitbox.bitmap = @selector.bitmap
        hitbox.opacity = 0
        return {
          hitbox: hitbox,
          icon: add_sprite(8, y + (SELECTOR_SIZE[1] - ICON_SIZE) / 2, NO_INITIAL_IMAGE),
          name: add_text(36, y + 2, 104, 16, nil.to_s, color: LIGHT_COLOR),
          status: add_text(36, y + 16, 104, 16, nil.to_s)
        }
      end

      # @param row [Hash]
      # @param level [Integer]
      def refresh_row(row, level)
        status = Fishing::Upgrades.status(@slot, level)
        row[:icon].bitmap = @icons
        row[:icon].src_rect.set((level - 1) * ICON_SIZE, 0, ICON_SIZE, ICON_SIZE)
        row[:icon].opacity = status == :locked ? 110 : 255
        row[:name].text = FishingUpgrades.level_name(@slot, level)
        row[:status].text = status_text(status, level)
        row[:status].load_color(STATUS_COLORS[status])
      end

      # @param status [Symbol]
      # @param level [Integer]
      # @return [String]
      def status_text(status, level)
        case status
        when :equipped then return FishingUpgrades.text(8)
        when :owned then return FishingUpgrades.text(9)
        when :locked then return FishingUpgrades.text(10)
        end

        return FishingUpgrades.money_text(Fishing::Upgrades.level_data(@slot, level)[:price])
      end
    end

    # Écran complet : titre, argent, canne, traits, emplacements et liste des niveaux
    class Composition < SpriteStack
      # @return [Integer]
      attr_reader :slot_index
      # @return [Integer]
      attr_reader :row_index

      # @param viewport [Viewport]
      def initialize(viewport)
        super(viewport)
        @slots = Fishing::UPGRADES.keys
        @slot_index = 0
        @row_index = 0
        create_header
        create_rod
        create_leaders
        create_slots
        create_panel
        select_slot(0)
      end

      def update
        return if panel_open?

        @slot_buttons[@slot_index].highlighted = (Graphics.frame_count / BLINK_DELAY).even?
      end

      # @return [Symbol]
      def current_slot
        return @slots[@slot_index]
      end

      # @return [Integer] niveau sélectionné (1-indexé)
      def current_level
        return @row_index + 1
      end

      # @return [Boolean]
      def panel_open?
        return @panel.visible
      end

      # @param index [Integer]
      def select_slot(index)
        @slot_buttons[@slot_index].highlighted = false
        @slot_index = index % @slots.size
        @slot_buttons[@slot_index].highlighted = true
      end

      # Ouvre la liste sur le niveau équipé, sinon sur le prochain à acheter
      def open_panel
        slot = current_slot
        level_count = Fishing::Upgrades.levels(slot).size
        @row_index = (Fishing::Upgrades.equipped_level(slot).nonzero? || Fishing::Upgrades.owned_level(slot) + 1).clamp(1, level_count) - 1
        slot_x = Fishing::Upgrades.config(slot)[:slot][0]
        panel_x = slot_x < viewport.rect.width / 2 ? viewport.rect.width - PANEL_SIZE[0] - PANEL_MARGIN : PANEL_MARGIN
        @slot_buttons[@slot_index].highlighted = true
        @panel.open(slot, panel_x, @icon_textures[slot], @row_index)
      end

      def close_panel
        @panel.visible = false
      end

      # @param index [Integer]
      # @return [Boolean] si la sélection a changé
      def select_row(index)
        index = index.clamp(0, Fishing::Upgrades.levels(current_slot).size - 1)
        return false if index == @row_index

        @row_index = index
        @panel.refresh(@row_index)
        return true
      end

      # À appeler après un achat ou un changement d'équipement
      def refresh
        @money.text = FishingUpgrades.money_text(PFM.game_state.money)
        @slot_buttons.each(&:refresh)
        @panel.refresh(@row_index) if panel_open?
      end

      # @return [Integer, nil]
      def slot_under_mouse
        return @slot_buttons.index(&:simple_mouse_in?)
      end

      # @return [Integer, nil]
      def row_under_mouse
        return @panel.row_under_mouse
      end

      # Libère la texture des traits (dessinée par le code, hors cache)
      def dispose_leaders
        @leaders_texture&.dispose
        @leaders_texture = nil
      end

      private

      def create_header
        add_text(8, 3, 160, 16, FishingUpgrades.text(4), color: LIGHT_COLOR)
        @money = add_text(170, 3, 142, 16, FishingUpgrades.money_text(PFM.game_state.money), 2, color: MONEY_COLOR)
      end

      def create_rod
        add_sprite(*ROD_POS, "#{FOLDER}rod")
      end

      # Traits reliant chaque carré à sa pièce (dessinés d'après slot / anchor de la config)
      def create_leaders
        width = viewport.rect.width
        height = viewport.rect.height
        image = Image.new(width, height)
        image.fill_rect(0, 0, width, height, Color.new(0, 0, 0, 0))
        color = Color.new(*LEADER_COLOR)
        @slots.each do |slot|
          config = Fishing::Upgrades.config(slot)
          slot_x, slot_y = config[:slot]
          draw_line(image, [slot_x + SLOT_SIZE / 2, slot_y + SLOT_SIZE / 2], config[:anchor], color)
          draw_disc(image, config[:anchor], 2, color)
        end
        @leaders_texture = Texture.new(width, height)
        image.copy_to_bitmap(@leaders_texture)
        image.dispose
        add_sprite(0, 0, NO_INITIAL_IMAGE).bitmap = @leaders_texture
      end

      def create_slots
        slot_texture = RPG::Cache.interface("#{FOLDER}slot")
        empty_texture = RPG::Cache.interface("#{FOLDER}empty")
        @icon_textures = @slots.to_h { |slot| [slot, RPG::Cache.interface("#{FOLDER}#{slot}")] }
        @slot_buttons = @slots.map do |slot|
          SlotButton.new(viewport, slot, slot: slot_texture, empty: empty_texture, icons: @icon_textures[slot])
        end
      end

      def create_panel
        textures = {
          panel: RPG::Cache.interface("#{FOLDER}panel"),
          selector: RPG::Cache.interface("#{FOLDER}selector")
        }
        row_count = @slots.map { |slot| Fishing::Upgrades.levels(slot).size }.max
        @panel = LevelPanel.new(viewport, textures, row_count)
        @panel.z = 10
      end

      # Trait de Bresenham
      # @param image [Image]
      # @param from [Array<Integer>]
      # @param to [Array<Integer>]
      # @param color [Color]
      def draw_line(image, from, to, color)
        x, y = from
        x1, y1 = to
        dx = (x1 - x).abs
        dy = -(y1 - y).abs
        step_x = x < x1 ? 1 : -1
        step_y = y < y1 ? 1 : -1
        error = dx + dy
        loop do
          image.fill_rect(x, y, 1, 1, color)
          break if x == x1 && y == y1

          double = 2 * error
          if double >= dy
            error += dy
            x += step_x
          end
          if double <= dx
            error += dx
            y += step_y
          end
        end
      end

      # @param image [Image]
      # @param center [Array<Integer>]
      # @param radius [Integer]
      # @param color [Color]
      def draw_disc(image, center, radius, color)
        cx, cy = center
        (-radius..radius).each do |dy|
          half = Math.sqrt(radius * radius - dy * dy).round
          image.fill_rect(cx - half, cy + dy, half * 2 + 1, 1, color)
        end
      end
    end
  end
end
