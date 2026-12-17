module UI
  # Module containing all the bag related UI
  module Bag
    # Utility showing the pocket list
    class PocketList < SpriteStack
      # @return [Integer] index of the current selected pocket
      attr_reader :index

      remove_const :ACTIVE_BASE_COORDINATES
      remove_const :INACTIVE_BASE_COORDINATES
      # Base coordinate of the active items
      ACTIVE_BASE_COORDINATES = [1, 192]
      # Base coordinate of the inactive items
      INACTIVE_BASE_COORDINATES = [1, 198]
    end
  end
end