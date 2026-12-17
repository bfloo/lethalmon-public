# choose_target crashes with "undefined method `dead?' for nil:NilClass" when the player confirms
# an empty ally slot (a real, legal cursor position: BattleUI::TargetSelection::Button#data= already
# accepts a nil pokemon for an empty double-battle slot, e.g. the ally slot left empty by an SOS call
# in a 1v2 fight). The core condition evaluates `target.dead?` before `target.nil?`
# (pokemonsdk/scripts/5 Battle/01 Scene/0 BattleUI/050 TargetSelectionAbstraction.rb:41), so a nil
# target blows up before the nil check is even reached — and even reordered, the very next line
# reads target.bank/target.position, which would still crash on nil. An empty slot isn't a valid
# target, so it should just be rejected (buzzer, stay in target selection) like any other invalid
# pick, the same way a dead target is still allowed through as a valid confirm.
module BattleUI
  module TargetSelectionAbstraction
    module NilSafeChooseTarget
      def choose_target
        if @targets.empty?
          @result = [1, 0]
          return true
        end

        target = @allow_selection ? @buttons[@index].data : @targets.first
        target = @targets.sample(random: @logic.generic_rng) if @move.target == :random_foe
        if @targets.include?(target) || target&.dead?
          @result = [target.bank, target.position]
          return true
        end

        return false
      end
    end

    prepend NilSafeChooseTarget
  end
end
