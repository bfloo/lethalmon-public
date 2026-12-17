module GamePlay
  module DeactivateBattleMode
    def initialize(...)
      super
      if $game_switches[155]
        @order = @order.dup  # protège Configs.game_options.order
        @order.delete(:battle_style)
        @options.delete(:battle_style)
      end
    end
  end

  class Options < BaseCleanUpdate::FrameBalanced
    prepend DeactivateBattleMode
  end
end