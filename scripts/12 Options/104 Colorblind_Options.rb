# Adds the "Barre de PV" and "Marqueurs stats" options (color-blind palettes, see 103 Colorblind_Palettes.rb)
# Texts are in Data/Text/Dialogs/24.csv (ids 31 to 43).
# The live preview shown in the description panel is in scripts/50 UI/006 Options/020 Colorblind_Preview.rb
module GamePlay
  class Options < BaseCleanUpdate::FrameBalanced
    PREDEFINED_OPTIONS[:hp_bar_palette] = [
      :hp_bar_palette, :choice, ColorblindPalettes::HP_BAR_PALETTES.keys,
      [[:ext_text, 24, 33], [:ext_text, 24, 34], [:ext_text, 24, 35], [:ext_text, 24, 42],
       [:ext_text, 24, 36], [:ext_text, 24, 43]],
      [:ext_text, 24, 31], [:ext_text, 24, 32], :hp_bar_palette
    ]
    PREDEFINED_OPTIONS[:stat_marker_palette] = [
      :stat_marker_palette, :choice, ColorblindPalettes::STAT_MARKER_PALETTES.keys,
      [[:ext_text, 24, 33], [:ext_text, 24, 39], [:ext_text, 24, 40], [:ext_text, 24, 41]],
      [:ext_text, 24, 37], [:ext_text, 24, 38], :stat_marker_palette
    ]
  end
end

module PFM
  class Options
    # Defaulted to 'classic' in 101 Persistent_Options_Sync.rb (new game and save load alike)
    attr_accessor :hp_bar_palette, :stat_marker_palette
  end
end
