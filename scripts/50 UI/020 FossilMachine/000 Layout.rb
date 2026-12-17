module UI
  # Positions et tailles de l'écran de la machine à fossiles.
  # C'est le seul endroit à modifier.
  module FossilMachine
    # Emplacements de fossile
    SLOT_SIZE = 40
    SLOT_POSITIONS = [[38, 44], [38, 128]].freeze
    # Flèche (éteinte et allumée, l'une sous l'autre dans l'image)
    ARROW_POS = [104, 93].freeze
    ARROW_SIZE = [52, 26].freeze
    # Chambre où apparaît le Pokémon
    RESULT_POS = [168, 46].freeze
    RESULT_SIZE = 120
    # Liste des fossiles : grille d'icônes par-dessus la chambre
    PICKER_POS = [164, 24].freeze
    PICKER_SIZE = [150, 184].freeze
    GRID_ORIGIN = [6, 22].freeze
    CELL_SIZE = 34
    CELL_PITCH = 35
    GRID_COLUMNS = 4
    GRID_ROWS = 4
  end
end
