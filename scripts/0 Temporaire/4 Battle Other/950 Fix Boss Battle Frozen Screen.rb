# Boss fights load several shaders/text files that a regular battle doesn't need yet in the
# session (color_shader, boss_aura_recolor, the boss banner dialogs...). That extra work, done
# inside Battle::Visual#create_graphics, can take longer than the 10 frames Graphics.freeze allows
# before it forces its own emergency transition (see "Graphics were frozen for too long, calling
# transition..." in pokemonsdk/scripts/0 Dependencies/1 LiteRGSS2/001 Graphics.rb:102/346). That
# emergency transition fires mid-construction of the scene and snapshots an incomplete frame, which
# then stays stuck on screen (message boxes invisible) until something else forces a full, clean
# Graphics.transition (e.g. opening/closing the party menu).
#
# Re-freezing right before create_graphics resets that 10-frame budget (Graphics.freeze skips
# re-snapshotting while already frozen, it only extends the countdown), giving the heavy boss asset
# loading its own full runway instead of eating into the one left over from the pre-battle setup.
module Battle
  class Scene
    module RefreshFreezeBudgetOnHeavyLoad
      def main_begin
        Graphics.freeze
        super
      end
    end

    prepend RefreshFreezeBudgetOnHeavyLoad
  end
end
