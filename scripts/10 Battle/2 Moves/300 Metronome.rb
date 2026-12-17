module Battle
  class Move
    # Metronome move
    class Metronome < Move
      ADDITIONNAL_CANNOT_BE_SELECTED = %i[
        aromatic_mist coaching
      ]

      CANNOT_BE_SELECTED_MOVES.concat(ADDITIONNAL_CANNOT_BE_SELECTED).uniq!
    end
  end
end