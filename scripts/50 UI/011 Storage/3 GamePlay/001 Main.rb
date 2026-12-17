module GamePlay
  # Storage scene
  class PokemonStorage < BaseCleanUpdate
    private

    def create_base_ui
      @base_ui = UI::StorageUI.new(@viewport, base_ui_texts, BASE_UI_KEYS)
    end
  end
end
