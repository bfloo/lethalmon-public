module PFM
  class Pokedex
    # Lève la restriction du moteur qui réserve les formes régionales au mode
    # national : le dex de Lethalmon est complet, il n'y a pas de national.
    module RegionalFormsAlwaysVisible
      # Tell whether the alternate forms of a creature should be displayed in the current dex state.
      # Regional forms are only shown in national mode; any other alternate form is always shown.
      # @param db_symbol [Symbol]
      # @return [Boolean]
      def show_form?(db_symbol)
        return true if super

        return REGIONAL_FORMS.include?(db_symbol)
      end
    end

    prepend RegionalFormsAlwaysVisible
  end
end
