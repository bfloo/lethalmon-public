module UI
  module ChooseStarter
    # Displays the face sprite of the Pokemon corresponding to the selected egg.
    # All sprites start hidden; only the one matching the selected index is shown.
    class PokemonPreview < SpriteStack
      # @param viewport [Viewport] the viewport for sprite rendering
      # @param eggs [Array<Hash>] the egg data from EggGrid
      def initialize(viewport, eggs)
        super(viewport, 0, 0, default_cache: :interface)
        @selected_index = 0
        @sprites = create_sprites(eggs)
        update_visibility
      end

      # Update the selected index and sprite visibility
      # @param index [Integer] the new selected index
      def selected_index=(index)
        @selected_index = index
        update_visibility
      end

      private

      # Create a pokemon sprite for each egg slot
      # @param eggs [Array<Hash>] the egg data
      # @return [Array<Sprite>] the array of pokemon sprites
      def create_sprites(eggs)
        sprites = []

        eggs.each do |egg|
          sprite_path = egg[:pokemon] ? LethalUtil.call_sprite(egg[:pokemon]) : 'starter/front/000'
          sprite = add_sprite(0, 0, sprite_path)

          sprite.x = 360 / 2 - sprite.width / 1.5
          sprite.y = 25
          sprite.visible = false

          sprites << sprite
        end

        return sprites
      end

      # Update pokemon sprite visibility based on selected index
      def update_visibility
        @sprites.each_with_index do |sprite, index|
          next unless sprite

          sprite.visible = (index == @selected_index)
        end
      end
    end
  end
end
